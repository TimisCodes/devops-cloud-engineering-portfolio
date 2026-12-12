#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y nodejs npm
command -v aws

mkdir -p /opt/three-tier-api
cd /opt/three-tier-api

cat > package.json <<'JSON'
{
  "name": "three-tier-api",
  "version": "1.0.0",
  "private": true,
  "description": "Demo Node.js API for an AWS three-tier architecture",
  "main": "server.js",
  "scripts": { "start": "node server.js" },
  "dependencies": { "pg": "^8.13.1" }
}
JSON

npm install --omit=dev

cat > server.js <<'NODE'
const http = require("http");
const { Pool } = require("pg");

const secretArn = process.env.DB_SECRET_ARN;
const region = process.env.AWS_REGION;
const dbHost = process.env.DB_HOST;
const dbName = process.env.DB_NAME;

let pool;

async function initializeDatabase() {
  const { execFileSync } = require("child_process");
  const raw = execFileSync(
    "aws",
    ["secretsmanager", "get-secret-value", "--secret-id", secretArn,
     "--region", region, "--query", "SecretString", "--output", "text"],
    { encoding: "utf8" }
  );
  const secret = JSON.parse(raw);

  pool = new Pool({
    host: dbHost,
    port: Number(secret.port || 5432),
    database: dbName,
    user: secret.username,
    password: secret.password,
    ssl: { rejectUnauthorized: false },
    connectionTimeoutMillis: 5000
  });

  await pool.query(`
    CREATE TABLE IF NOT EXISTS visits (
      id BIGSERIAL PRIMARY KEY,
      visited_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
}

const server = http.createServer(async (req, res) => {
  res.setHeader("Content-Type", "application/json");

  if (req.url === "/health") {
    res.writeHead(200);
    return res.end(JSON.stringify({ status: "healthy" }));
  }

  if (req.url === "/" || req.url.startsWith("/api")) {
    try {
      await pool.query("INSERT INTO visits DEFAULT VALUES");
      const result = await pool.query("SELECT COUNT(*)::int AS visits FROM visits");
      res.writeHead(200);
      return res.end(JSON.stringify({
        message: "Hello from the application tier",
        database: "connected",
        totalVisits: result.rows[0].visits
      }));
    } catch (error) {
      console.error("Database request failed:", error.message);
      res.writeHead(503);
      return res.end(JSON.stringify({ error: "Database temporarily unavailable" }));
    }
  }

  res.writeHead(404);
  res.end(JSON.stringify({ error: "Not found" }));
});

initializeDatabase()
  .then(() => server.listen(3000, "0.0.0.0", () => {
    console.log("API listening on port 3000");
  }))
  .catch(error => {
    console.error("Application startup failed:", error);
    process.exit(1);
  });
NODE

cat > /etc/systemd/system/three-tier-api.service <<SERVICE
[Unit]
Description=Three Tier Node.js API
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=/opt/three-tier-api
Environment=AWS_REGION=${aws_region}
Environment=DB_HOST=${db_endpoint}
Environment=DB_NAME=${db_name}
Environment=DB_SECRET_ARN=${db_secret_arn}
ExecStart=/usr/bin/node /opt/three-tier-api/server.js
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable three-tier-api
systemctl start three-tier-api


#!/bin/bash

set -e

APP_ROOT=~/Shuttler/app

cleanup() {
    echo ""
    echo "Stopping Shuttler stack..."

    pkill -f "vite" || true
    pkill -f "simulator.py" || true
    pkill -f "spring-boot:run" || true
    pkill -f "java" || true
    pkill -f "node" || true

    echo "All services stopped."
    exit 0
}

trap cleanup SIGINT SIGTERM

echo "=================================="
echo "Starting Shuttler Stack"
echo "=================================="

echo ""
echo "[1/4] Starting MariaDB..."
sudo systemctl start mariadb

sleep 3

echo ""
echo "[2/4] Starting GPS Simulator..."
cd "$APP_ROOT/gps_simulator"

source venv/bin/activate
python simulator.py &
GPS_PID=$!
deactivate

echo "GPS Simulator PID: $GPS_PID"

sleep 5

echo ""
echo "[3/4] Starting Spring Boot Backend..."
cd "$APP_ROOT/etaengine"

export DB_USERNAME=etauser
export DB_PASSWORD=password123

mvn spring-boot:run &
BACKEND_PID=$!

echo "Backend PID: $BACKEND_PID"

echo ""
echo "Waiting for backend to stabilize..."

sleep 15

echo ""
echo "[4/4] Starting React Frontend..."
cd "$APP_ROOT/frontend"

npm run dev &
FRONTEND_PID=$!

echo "Frontend PID: $FRONTEND_PID"

sleep 5

echo ""
echo "=================================="
echo "Shuttler Stack Running"
echo "=================================="
echo "Frontend : http://localhost:5173"
echo "Backend  : http://localhost:8080"
echo "Simulator: ws://localhost:8765"
echo "=================================="
echo ""
echo "Press Ctrl+C to stop everything"

wait
```

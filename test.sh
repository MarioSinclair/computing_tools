#!/bin/bash
# Checks the Nginx -> Flask setup. Exits with 1 if any test fails.

fail=0

echo "Test 1: Host can reach Flask through Nginx (localhost:8080/health)"
if curl -s http://localhost:8080/health | grep -q "ok"; then
  echo "  PASS"
else
  echo "  FAIL"
  fail=1
fi

echo "Test 2: Nginx container can reach Flask by container name (http://flask:5000)"
if docker exec nginx wget -qO- http://flask:5000/health | grep -q "ok"; then
  echo "  PASS"
else
  echo "  FAIL"
  fail=1
fi

echo "Test 3: Flask has no ports published to the host"
if ports=$(docker port flask) && [ -z "$ports" ]; then
  echo "  PASS"
else
  echo "  FAIL (Flask should be private)"
  fail=1
fi

if [ $fail -eq 0 ]; then
  echo "All tests passed"
else
  echo "Some tests failed"
fi
exit $fail

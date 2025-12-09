#!/bin/bash
# Script om database inhoud te bekijken

export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"

echo "=== Database Overzicht ==="
echo ""

echo "📊 Aantal records per tabel:"
psql -d creative_code -c "
SELECT 
    'user' as tabel, COUNT(*) as aantal FROM \"user\"
UNION ALL SELECT 'challenge', COUNT(*) FROM challenge
UNION ALL SELECT 'user_challenge', COUNT(*) FROM user_challenge
UNION ALL SELECT 'history', COUNT(*) FROM history
UNION ALL SELECT 'auth_session', COUNT(*) FROM auth_session
UNION ALL SELECT 'verification_code', COUNT(*) FROM verification_code
UNION ALL SELECT 'connection_session', COUNT(*) FROM connection_session
UNION ALL SELECT 'connection_photos', COUNT(*) FROM connection_photos
UNION ALL SELECT 'daily_challenge_state', COUNT(*) FROM daily_challenge_state
ORDER BY tabel;
"

echo ""
echo "👤 Users:"
psql -d creative_code -c "SELECT id, username, email, total_points, verified, created_at FROM \"user\" LIMIT 10;"

echo ""
echo "🎯 Challenges:"
psql -d creative_code -c "SELECT id, title, description, points, difficulty, category FROM challenge LIMIT 10;"

echo ""
echo "📝 User Challenges:"
psql -d creative_code -c "SELECT id, user_id, challenge_id, completed, type, challenge_title FROM user_challenge LIMIT 10;"

echo ""
echo "📧 Verification Codes (laatste 5):"
psql -d creative_code -c "SELECT id, user_id, expires_at, used, created_at FROM verification_code ORDER BY created_at DESC LIMIT 5;"


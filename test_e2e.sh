#!/bin/bash

echo "🚀 정산 앱 E2E 테스트 시작"
echo "================================"

# 앱 실행
echo "📱 앱 실행 중..."
flutter run -d chrome --web-port=8080 &
APP_PID=$!

# 앱이 시작될 때까지 대기
echo "⏳ 앱 시작 대기 중..."
sleep 15

# 브라우저에서 테스트 실행
echo "🧪 E2E 테스트 실행 중..."

# Chrome DevTools Protocol을 사용한 자동화 테스트
cat > test_e2e.js << 'EOF'
const puppeteer = require('puppeteer');

async function runE2ETest() {
  const browser = await puppeteer.launch({ headless: false });
  const page = await browser.newPage();
  
  try {
    // 앱 페이지로 이동
    await page.goto('http://localhost:8080');
    
    // 로그인 페이지 확인
    await page.waitForSelector('text=로그인', { timeout: 10000 });
    console.log('✅ 로그인 페이지 로드 성공');
    
    // 이메일 입력
    await page.type('input[type="email"]', 'test1@example.com');
    console.log('✅ 이메일 입력 완료');
    
    // 비밀번호 입력
    await page.type('input[type="password"]', '1234');
    console.log('✅ 비밀번호 입력 완료');
    
    // 로그인 버튼 클릭
    await page.click('button:has-text("로그인")');
    console.log('✅ 로그인 버튼 클릭 완료');
    
    // 정산 관리 페이지 로드 대기
    await page.waitForSelector('text=정산 관리', { timeout: 10000 });
    console.log('✅ 정산 관리 페이지 로드 성공');
    
    // 새 정산 만들기 버튼 클릭
    await page.click('button:has-text("새 정산 만들기")');
    console.log('✅ 새 정산 만들기 버튼 클릭 완료');
    
    console.log('🎉 모든 E2E 테스트 통과!');
    
  } catch (error) {
    console.error('❌ E2E 테스트 실패:', error);
    process.exit(1);
  } finally {
    await browser.close();
  }
}

runE2ETest();
EOF

# Node.js가 설치되어 있는지 확인
if command -v node &> /dev/null; then
    if command -v npm &> /dev/null; then
        # Puppeteer 설치
        npm install puppeteer
        # E2E 테스트 실행
        node test_e2e.js
    else
        echo "❌ npm이 설치되어 있지 않습니다."
    fi
else
    echo "❌ Node.js가 설치되어 있지 않습니다."
    echo "💡 수동 테스트를 위해 브라우저에서 http://localhost:8080 을 열어주세요."
fi

# 앱 종료
echo "🛑 앱 종료 중..."
kill $APP_PID 2>/dev/null

echo "✅ E2E 테스트 완료!"


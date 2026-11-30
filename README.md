# 특별실 예약

링크만 있으면 누구나 로그인 없이 특별실을 예약하고, 모두가 같은 예약 현황을 볼 수 있는 페이지입니다.

- 화면: `index.html` 한 파일 (Vercel로 배포)
- 저장소: Supabase `bookings` 테이블 (`setup.sql` 참고)
- 특별실 이름과 교시 시간은 `index.html` 위쪽 `ROOMS`, `PERIODS`에서 고칠 수 있습니다.
- 예약 취소는 그 예약을 입력한 기기·브라우저에서만 가능합니다. 관리자가 지워야 할 때는 Supabase 대시보드의 Table Editor에서 해당 줄을 삭제하세요.

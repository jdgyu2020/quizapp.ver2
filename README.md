# 전자회로 필기 퀴즈

고2 대상 전자회로 100문항 모바일 퀴즈입니다. 기존 문제은행, 오답 노트, 학생 대시보드, 배경 이미지 `bg.png`를 유지하면서 응시 결과를 Supabase에 저장합니다.

## 연결 정보

- Supabase 프로젝트: `circuit-quiz-classroom` (Seoul region)
- 테이블: `public.quiz_attempts`
- 학생은 이름·반·번호를 입력합니다. 제출한 점수와 문항별 정오답이 기록됩니다.
- 학생 브라우저는 응시 기록을 추가할 수 있고, 전체 응시 결과는 교사 역할 계정만 조회합니다. RLS가 활성화되어 있습니다.
- 앱에는 브라우저 공개용 Supabase publishable key만 있습니다. service role/secret key는 포함하지 마세요.

## 교사 계정

1. Supabase Dashboard → Authentication → Users에서 교사 사용자를 초대합니다.
2. SQL Editor에서 이메일을 실제 교사 계정으로 바꿔 실행합니다.

```sql
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"teacher"}'::jsonb
where email = 'teacher@school.kr';
```

3. 앱에서 교사용 페이지를 열고 해당 계정으로 로그인합니다.

## GitHub Pages 배포

저장소의 Settings → Pages에서 Build and deployment의 Source를 GitHub Actions로 설정합니다. 이후 main 브랜치에 변경을 올리면 `.github/workflows/pages.yml`이 루트의 `index.html`과 `bg.png`를 배포합니다. Actions에서 완료를 확인한 뒤 Settings → Pages에 표시되는 URL을 학생에게 공유하세요.

## 개인정보와 기록

학생 이름, 반, 번호, 응시 점수를 클라우드에 저장합니다. 수업 적용 전에 학교의 개인정보 처리 기준, 학생 안내, 보관 기간에 맞춰 사용하세요. 앱의 학생 초기화 버튼은 해당 기기의 로컬 기록만 지우며 Supabase 기록은 지우지 않습니다.

현재 앱은 브라우저에서 채점하므로 개발자 도구로 요청을 바꾸면 점수를 조작할 수 있습니다. 성적 평가에 사용할 경우 Edge Function 등 서버에서 정답을 검증하고 점수를 계산하도록 보강해야 합니다.

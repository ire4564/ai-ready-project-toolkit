#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(pwd)"
AGENT_DIR="$PROJECT_DIR/agent"

if [ ! -d "$AGENT_DIR" ]; then
  echo "[setup-claude] agent/ 폴더가 없습니다. 건너뜁니다."
  exit 0
fi

COMMANDS_DIR="$PROJECT_DIR/.claude/commands"
mkdir -p "$COMMANDS_DIR"

echo "[setup-claude] .claude/commands/commit.md 생성..."
cp "$AGENT_DIR/COMMIT.md" "$COMMANDS_DIR/commit.md"

echo "[setup-claude] CLAUDE.md 생성..."
cat > "$PROJECT_DIR/CLAUDE.md" << 'CLAUDE_EOF'
# Project Rules

## 작업 전 필독

새 작업을 시작하기 전에 반드시 아래 파일을 읽는다:

1. `agent/PROJECT_CONTEXT.md` — 스택, 아키텍처, 전체 규칙
2. `agent/GLOSSARY.md` — 네이밍, 케이스, 선언 방식

작업 요청 포맷 → `agent/TASK_TEMPLATE.md`
작업 중 체크리스트 → `agent/CHECKLISTS.md`
커밋 형식 → `agent/COMMIT.md` 또는 `/commit` 명령어

## MUST NOT — 절대 금지

코드를 작성하기 전에 이 목록을 확인한다.

- `any` 사용 금지 (TypeScript strict)
- Mock 데이터 / 가짜 구현 금지
- 직접 DOM 조작 금지
- `console.log` 프로덕션 코드에 남기기 금지
- `feature` 간 직접 import 금지 (반드시 `app`에서 조합)
- `shared → features` 역방향 의존 금지
- 파라미터 3개 초과 금지 (객체로 묶기)
- 중첩 if/else 금지 (early return 사용)
- 요청하지 않은 기능 추가 금지
- 의존성에 `^` 버전 금지 (exact 버전만)
- `dangerouslySetInnerHTML` 금지

## Architecture

```
app → features → shared  (단방향, 역방향 금지)
```

- `app/`: 라우팅, 레이아웃 (얇게 유지, 비즈니스 로직 금지)
- `features/[name]/`: components/, hooks/, api.ts, *.types.ts, index.ts
- `features/[name]/index.ts`: Public API만 export (내부 직접 import 금지)
- `shared/`: 범용 UI, 공용 훅, 유틸, 타입, 상수

## Stack

Next.js App Router / TypeScript strict / Tailwind CSS + shadcn/ui
TanStack Query (서버 상태) / Zustand (클라이언트 상태)
React Hook Form + Zod / Auth.js / Firebase / pnpm

## Workflow

- 설계 결정이 필요하면 구현 전에 개발자에게 먼저 확인한다
- 요청한 것만 구현한다. 오버엔지니어링 금지
- TDD: 테스트 작성 → 최소 구현 → 리팩토링
- 개발 순서: 테스트 → 타입 정의 → 최소 구현 → 리팩토링

## Quality Gates (PR 전 전체 통과 필수)

```
tsc --noEmit        → 0 errors
eslint .            → 0 errors
prettier --check .  → 0 mismatches
jest --ci           → all pass
next build          → success
```

## 문제 해결 우선순위

1. 실제 동작하는 해결책
2. 기존 코드 패턴 일관성
3. 타입 안전성
4. 테스트 가능한 구조
CLAUDE_EOF

echo "[setup-claude] 완료!"
echo "  - CLAUDE.md"
echo "  - .claude/commands/commit.md"

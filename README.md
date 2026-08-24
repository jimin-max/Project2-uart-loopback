# UART Loopback FPGA Project

Verilog HDL로 구현한 FPGA 기반 UART Loopback 프로젝트입니다. 외부 장치에서 `RX`로 수신한 8비트 데이터를 FPGA 내부에서 복원한 뒤, 동일한 데이터를 `TX`로 자동 재전송합니다. PC의 시리얼 터미널에서 송신 데이터와 반환 데이터를 비교하여 UART 송수신 동작을 확인할 수 있습니다.

## 프로젝트 주요 기능

- 9,600 bps UART 통신
- 8 data bits, parity 없음, 1 stop bit의 8-N-1 프레임
- 100 MHz 시스템 클럭 기반 Baud tick 생성
- 수신 안정성을 위한 16배 오버샘플링
- 2단 동기화 레지스터를 이용한 비동기 `RX` 입력 처리
- FSM 기반 UART 송신기와 수신기
- 한 바이트 수신 완료 시 같은 데이터를 자동 재전송하는 Loopback

## 동작 구조

```text
외부 장치
   │
   │ RX (9,600 bps)
   ▼
+---------+   rx_data / rx_done   +---------+
| UART RX | ────────────────────▶ | UART TX |
+---------+                       +---------+
     ▲                                  │
     │ 16x Baud Tick                    │ TX
     └──────────┬───────────────────────┘
                │
        +---------------+
        | Baud Tick Gen |
        +---------------+
                ▲
                │ 100 MHz Clock
```

1. 외부 장치가 `rx` 입력으로 UART 데이터를 전송합니다.
2. `uart_rx`가 Start bit를 감지하고 데이터 8비트를 LSB부터 수신합니다.
3. 한 바이트 수신이 끝나면 `rx_done`이 활성화됩니다.
4. 최상위 Loopback 모듈이 `rx_data`를 송신 데이터로, `rx_done`을 송신 시작 신호로 전달합니다.
5. `uart_tx`가 수신한 바이트를 `tx` 출력으로 재전송합니다.

## UART 사양

| 항목 | 설정 |
| --- | --- |
| 시스템 클럭 | 100 MHz |
| Baud rate | 9,600 bps |
| Data bits | 8 bit |
| Parity | None |
| Stop bit | 1 bit |
| Bit 순서 | LSB First |
| 수신 방식 | 16배 오버샘플링 |
| Reset | 비동기 Active-High |

## 주요 모듈

| 파일 | 역할 |
| --- | --- |
| `uart_loopback.v` | 수신 데이터와 완료 신호를 송신부에 연결하는 최상위 모듈 |
| `uart.v` | UART TX, RX 및 Baud tick 생성기를 통합하는 모듈 |
| `uart_rx.v` | UART 직렬 데이터를 8비트 병렬 데이터로 복원하는 수신 FSM |
| `uart_tx.v` | 8비트 데이터를 UART 프레임으로 직렬화하는 송신 FSM |
| `baud_tick_gen.v` | 100 MHz 클럭에서 9,600 × 16 Hz tick을 생성하는 모듈 |

## 최상위 모듈 입출력

합성 시 Top Module은 `uart_loopback`으로 설정합니다.

| 신호 | 방향 | 설명 |
| --- | --- | --- |
| `clk` | Input | 100 MHz 시스템 클럭 |
| `rst` | Input | 비동기 Active-High Reset |
| `rx` | Input | 외부 장치에서 들어오는 UART 직렬 데이터 |
| `tx` | Output | 수신 데이터를 반환하는 UART 직렬 데이터 |

## 디렉터리 구성

```text
Project2-uart-loopback/
├── README.md
├── 유지민_20260427_UART_LOOPBACK_발표자료.pdf
└── 유지민_20260427_UART_LOOPBACK_소스코드/
    └── new/
        ├── baud_tick_gen.v
        ├── uart.v
        ├── uart_loopback.v
        ├── uart_rx.v
        └── uart_tx.v
```

## 실행 및 확인 방법

1. FPGA 프로젝트에 [`유지민_20260427_UART_LOOPBACK_소스코드/new`](./유지민_20260427_UART_LOOPBACK_소스코드/new) 폴더의 Verilog 파일을 추가합니다.
2. 합성 대상 Top Module을 `uart_loopback`으로 설정합니다.
3. 보드 제약 파일에서 100 MHz 클럭, Reset, UART RX/TX 핀을 연결합니다.
4. PC와 FPGA를 UART로 연결합니다.
5. 시리얼 터미널을 `9,600 bps`, `8-N-1`, Flow Control 없음으로 설정합니다.
6. 문자를 전송하고 같은 문자가 터미널로 반환되는지 확인합니다.

## 발표 자료

프로젝트의 상세 설명은 [UART LOOPBACK 발표 자료](./유지민_20260427_UART_LOOPBACK_발표자료.pdf)에서 확인할 수 있습니다.

## 개발 환경

- Language: Verilog HDL
- Input Clock: 100 MHz
- Communication: UART 9,600 bps, 8-N-1
- Top Module: `uart_loopback`

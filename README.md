# UART Loopback FPGA Project

Verilog HDL로 구현한 FPGA 기반 UART Loopback 통신 프로젝트입니다. PC 또는 외부 장치가 FPGA의 `RX` 핀으로 전송한 8비트 데이터를 수신한 뒤, 같은 데이터를 `TX` 핀으로 즉시 재전송합니다. 반환된 데이터를 비교하여 UART 송신부와 수신부의 정상 동작을 확인할 수 있습니다.

## 주요 기능

- 9,600 bps UART 직렬 통신
- 8비트 데이터, Start bit 1개, Stop bit 1개로 구성된 8-N-1 프레임
- 100 MHz 시스템 클럭 기반 Baud tick 생성
- 안정적인 수신을 위한 16배 오버샘플링
- 2단 동기화 레지스터를 이용한 비동기 `RX` 신호 처리
- FSM 기반 UART 송신 및 수신 제어
- 수신 완료 시 같은 데이터를 자동 재전송하는 Loopback
- `rx_done`, `tx_busy` 상태 신호 제공

## 동작 과정

```text
PC / External Device
        |
        | UART RX (9,600 bps)
        v
   +---------+     rx_data / rx_done     +---------+
   | UART RX | ------------------------> | UART TX |
   +---------+                           +---------+
        ^                                      |
        |          16x Baud Tick               | UART TX
        +-----------+  +-----------------------+
                    |  |
              +-----------------+
              | Baud Tick Gen.  |
              +-----------------+
                    ^
                    |
               100 MHz Clock
```

1. 외부 장치가 `rx` 입력으로 UART 데이터를 전송합니다.
2. `uart_rx`가 Start bit를 감지하고 8개의 데이터 bit를 LSB부터 수신합니다.
3. 한 바이트 수신이 끝나면 `rx_done`이 활성화됩니다.
4. Loopback 연결을 통해 수신 데이터와 완료 신호가 송신부로 전달됩니다.
5. `uart_tx`가 같은 바이트를 `tx` 출력으로 다시 전송합니다.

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

## 주요 모듈

| 모듈 | 설명 |
| --- | --- |
| `uart_loopback.v` | 수신 데이터를 송신부로 연결하는 최상위 모듈 |
| `uart.v` | UART TX, RX 및 Baud tick 생성기를 통합하는 모듈 |
| `uart_rx.v` | UART 프레임을 수신하여 8비트 병렬 데이터로 복원하는 FSM |
| `uart_tx.v` | 8비트 데이터를 UART 프레임으로 직렬 전송하는 FSM |
| `baud_tick_gen.v` | 100 MHz 클럭에서 9,600 × 16 Hz Baud tick 생성 |

## 최상위 입출력

`uart_loopback` 모듈의 포트 구성입니다.

| 신호 | 방향 | 설명 |
| --- | --- | --- |
| `clk` | Input | 100 MHz 시스템 클럭 |
| `rst` | Input | 비동기 Active-High Reset |
| `rx` | Input | 외부 장치에서 수신하는 UART 직렬 데이터 |
| `tx` | Output | 수신한 데이터를 반환하는 UART 직렬 데이터 |

## 디렉터리 구성

```text
유지민_20260427_UART_LOOPBACK/
├── 유지민_20260427_UART_LOOPBACK_소스코드/
│   └── new/
│       ├── uart_loopback.v
│       ├── uart.v
│       ├── uart_rx.v
│       ├── uart_tx.v
│       └── baud_tick_gen.v
├── 유지민_20260427_UART_LOOPBACK_발표자료.pptx
├── 유지민_20260427_UART_LOOPBACK_완료보고서.pdf
├── 유지민_20260427_UART_LOOPBACK_일정표.xlsx
└── 개발 일지
```

## 사용 방법

1. 합성 대상 Top Module을 `uart_loopback`으로 설정합니다.
2. FPGA의 시스템 클럭, Reset, UART RX/TX 핀을 보드 제약 파일에 연결합니다.
3. PC와 FPGA를 UART로 연결합니다.
4. 시리얼 터미널을 `9,600 bps`, `8-N-1`, Flow Control 없음으로 설정합니다.
5. 문자를 전송하고 동일한 문자가 터미널로 반환되는지 확인합니다.

## 개발 환경

- Language: Verilog HDL
- Input Clock: 100 MHz
- Communication: UART 9,600 bps, 8-N-1
- Top Module: `uart_loopback`

주요 Verilog 소스는 [`유지민_20260427_UART_LOOPBACK_소스코드/new`](./유지민_20260427_UART_LOOPBACK/유지민_20260427_UART_LOOPBACK_소스코드/new) 폴더에 있습니다.

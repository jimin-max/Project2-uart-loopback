# UART Loopback 프로젝트

## 프로젝트 소개

이 프로젝트는 **Verilog HDL로 구현한 FPGA 기반 UART Loopback 통신 설계**입니다. PC 또는 외부 장치에서 UART의 `RX` 핀으로 수신한 8비트 데이터를 FPGA 내부에서 처리한 뒤, 동일한 데이터를 `TX` 핀으로 다시 전송합니다.

수신한 문자가 그대로 되돌아오는지 확인하여 UART 송신기와 수신기의 동작을 검증할 수 있습니다.

## 주요 기능

- 9,600 bps UART 직렬 통신
- 8비트 데이터 송수신
- Start bit 1개, Stop bit 1개를 사용하는 기본 UART 프레임
- 16배 오버샘플링용 Baud tick 생성
- RX 입력 동기화를 통한 비동기 신호 처리
- FSM 기반 UART 송신·수신 제어
- 수신 완료 즉시 동일 데이터를 재전송하는 Loopback
- 송신 중 상태를 나타내는 `tx_busy` 신호 제공

## 동작 흐름

1. 외부 장치가 FPGA의 `rx` 입력으로 UART 데이터를 전송합니다.
2. `uart_rx`가 Start bit와 8개의 데이터 bit를 순서대로 수신합니다.
3. 한 바이트의 수신이 끝나면 `rx_done` 신호가 발생합니다.
4. Loopback 모듈이 수신 데이터와 `rx_done`을 UART 송신부에 전달합니다.
5. `uart_tx`가 같은 데이터를 `tx` 출력으로 다시 전송합니다.

## 주요 모듈

- `uart_loopback.v`: 수신 데이터가 송신부로 되돌아가도록 연결하는 최상위 모듈
- `uart.v`: UART 송신부, 수신부 및 Baud tick 생성기를 통합하는 모듈
- `uart_rx.v`: UART 데이터를 수신하고 한 바이트로 복원하는 FSM
- `uart_tx.v`: 입력된 한 바이트를 UART 프레임으로 직렬 전송하는 FSM
- `baud_tick_gen.v`: 100 MHz 입력 클럭에서 9,600 bps 통신을 위한 16배 Baud tick 생성

## 기본 입출력

| 신호 | 방향 | 설명 |
|---|---|---|
| `clk` | 입력 | FPGA 시스템 클럭(100 MHz 기준) |
| `rst` | 입력 | UART 회로 초기화 |
| `rx` | 입력 | 외부 장치에서 들어오는 UART 직렬 데이터 |
| `tx` | 출력 | 수신 데이터를 그대로 반환하는 UART 직렬 데이터 |

주요 Verilog 소스는 [`유지민_20260427_UART_LOOPBACK_소스코드/new`](./유지민_20260427_UART_LOOPBACK/유지민_20260427_UART_LOOPBACK_소스코드/new) 폴더에 있습니다. 프로젝트에는 개발 일지, 일정표, 완료 보고서와 발표 자료도 포함되어 있습니다.

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ClockCycles
from pathlib import Path
from collections import Counter

HERE = Path(__file__).parent


def read_ids(fname):
    return [int(l) for l in (HERE / fname).read_text().split()]


def reference(ids):
    top3 = [id_ for id_, _ in Counter(ids).most_common(3)]
    return top3[0] * top3[1] * top3[2]

def reference_least(ids):
    least3 = [id_ for id_, _ in Counter(ids).most_common()[:-4:-1]]
    return least3[0] * least3[1] * least3[2]


async def run_dut(dut, ids):
    cocotb.start_soon(Clock(dut.clk, 10, "ns").start())

    dut.reset.value = 1
    dut.in_valid.value = 0
    dut.in_last.value = 0
    dut.data.value = 0
    await ClockCycles(dut.clk, 2)
    dut.reset.value = 0

    for x in ids:
        dut.in_valid.value = 1
        dut.data.value = x
        await RisingEdge(dut.clk)
    dut.in_valid.value = 0

    dut.in_last.value = 1
    await RisingEdge(dut.clk)
    dut.in_last.value = 0

    for _ in range(2000):
        await RisingEdge(dut.clk)
        if dut.done.value == 1:
            break
    else:
        assert False, "timed out waiting for done"
    return int(dut.commonid.value), int(dut.commonidlow.value)


@cocotb.test()
async def test_input(dut):
    ids = read_ids("input.txt")
    expected = reference(ids)
    expected_least = reference_least(ids)
    got, got_low = await run_dut(dut, ids)
    dut._log.info(f"input: got {got}, reference {expected}, reference_least {expected_least}")
    assert got == expected
    assert got_low == expected_least
// synopsys translate_off
`timescale 1 ps / 1 ps
// synopsys translate_on
module fifo_generator_1000 (
	clock,
	data,
	rdreq,
	wrreq,
	almost_full,
	empty,
	full,
	usedw,
	q
	);

	input    clock;
	input    [31:0]    data;
	input    rdreq;
	input    wrreq;
	output    almost_full;
	output    empty;
	output    full;
	output    [9:0]    usedw;
	output    [31:0]    q;

	scfifo    scfifo (
		.clock (clock),
		.sclr (),
		.wrreq (wrreq),
		.aclr (),
		.data (data),
		.rdreq (rdreq),
		.usedw (usedw),
		.empty (empty),
		.full (full),
		.q (q),
		.almost_empty (),
		.almost_full (almost_full)
	);

	defparam
		scfifo.add_ram_output_register = "ON",
		scfifo.almost_full_value = 1010,
		scfifo.intended_device_family = "Stratix",
		scfifo.lpm_hint = "RAM_BLOCK_TYPE=M4K",
		scfifo.lpm_numwords = 1024,
		scfifo.lpm_showahead = "OFF",
		scfifo.lpm_type = "scfifo",
		scfifo.lpm_width = 32,
		scfifo.lpm_widthu = 10,
		scfifo.overflow_checking = "ON",
		scfifo.underflow_checking = "ON",
		scfifo.use_eab = "ON";
endmodule
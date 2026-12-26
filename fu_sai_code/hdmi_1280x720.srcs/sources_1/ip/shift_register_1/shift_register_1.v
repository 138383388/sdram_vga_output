`timescale 1 ps / 1 ps
module shift_register_1 (
	clock,
	shiftin,
	shiftout,
	clken,
	taps);

	input	  clock;
	input	[7:0]  shiftin;
	input	  clken;
	output	[7:0]  shiftout;
	output	[15:0]  taps;

	altshift_taps	ALTSHIFT_TAPS_component (
			.clock 		(clock			),
			.shiftin 	(shiftin		),
			.shiftout 	(shiftout		),
			.taps 		(taps			),
			.aclr 		(1'b0 	  		),
			.clken 		(clken)
			);

defparam
	ALTSHIFT_TAPS_component.intended_device_family = "Stratix",
	ALTSHIFT_TAPS_component.lpm_hint = "RAM_BLOCK_TYPE=M4K",
	ALTSHIFT_TAPS_component.lpm_type = "altshift_taps",
	ALTSHIFT_TAPS_component.number_of_taps = 2,
	ALTSHIFT_TAPS_component.tap_distance = 256,
	ALTSHIFT_TAPS_component.width = 8;

endmodule


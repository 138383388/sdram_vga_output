//#M4K
module m4k_ram_his(
address,
clock,
data,
wren,
q);

input	[7:0]  address;
input	[31:0]  data;
input	  wren;
input	  clock;
output	[31:0]  q;

wire	[31:0] sub_wire0;
wire	[31:0] q = sub_wire0 [31:0];

altsyncram	altsyncram_component (
                .wren_a (wren),
                .aclr0 (1'b0),
                .clock0 (clock),
                .byteena_a (1'b1),
                .address_a (address),
                .data_a (data),
                .q_a (sub_wire0),
                .aclr1 (1'b0),
                .address_b (1'b1),
                .addressstall_a (1'b0),
                .addressstall_b (1'b0),
                .byteena_b (1'b1),
                .clock1 (1'b1),
                .clocken0 (1'b1),
                .clocken1 (1'b1),
                .clocken2 (1'b1),
                .clocken3 (1'b1),
                .data_b (1'b1),
                .eccstatus (),
                .q_b (),
                .rden_a (1'b1),
                .rden_b (1'b1),
                .wren_b (1'b0));
defparam
        altsyncram_component.address_aclr_a = "NONE",
        altsyncram_component.indata_aclr_a = "NONE",
        altsyncram_component.intended_device_family = "Stratix",
        altsyncram_component.lpm_hint = "ENABLE_RUNTIME_MOD=NO",
        altsyncram_component.lpm_type = "altsyncram",
        altsyncram_component.numwords_a = 256,
        altsyncram_component.operation_mode = "SINGLE_PORT",
        altsyncram_component.outdata_aclr_a = "NONE",
        altsyncram_component.outdata_reg_a = "CLOCK0",
        altsyncram_component.power_up_uninitialized = "FALSE",
        altsyncram_component.ram_block_type = "M4K",
        altsyncram_component.widthad_a = 8,
        altsyncram_component.width_a =  32,
        altsyncram_component.width_byteena_a = 1,
        altsyncram_component.wrcontrol_aclr_a = "NONE",
        altsyncram_component.init_file = "UNUSED";

endmodule

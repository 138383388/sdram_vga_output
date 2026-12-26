`timescale 1 ps/ 1 ps

module gray_tb;

    // Inputs
    reg clk;
    reg rst_n;
    reg pre_frame_vsync;
    reg pre_frame_href;
    reg pre_frame_de;
    reg [15:0] pre_rgb;
    
    // Outputs
    wire post_frame_vsync;
    wire post_frame_href;
    wire post_frame_de;
    wire [15:0] post_rgb;
    
    // Instantiate the Unit Under Test (UUT)
    Ycbcr uut (
        .clk(clk), 
        .rst_n(rst_n), 
        .pre_frame_vsync(pre_frame_vsync), 
        .pre_frame_href(pre_frame_href), 
        .pre_frame_de(pre_frame_de), 
        .pre_rgb(pre_rgb), 
        .post_frame_vsync(post_frame_vsync), 
        .post_frame_href(post_frame_href), 
        .post_frame_de(post_frame_de), 
        .post_rgb(post_rgb)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz clock
    end
    
    initial begin
        // Initialize Inputs
        rst_n = 0;
        pre_frame_vsync = 0;
        pre_frame_href = 0;
        pre_frame_de = 0;
        pre_rgb = 0;
        
        // Wait 100 ns for global reset to finish
        #100;
        rst_n = 1;
        
        // Test case 1: White pixel (RGB565: 16'hFFFF)
        #10;
        pre_frame_de = 1;
        pre_frame_href = 1;
        pre_rgb = 16'hFFFF; // R=5'b11111, G=6'b111111, B=5'b11111
        #10;
        pre_frame_de = 0;
        pre_frame_href = 0;
        
        // Test case 2: Black pixel (RGB565: 16'h0000)
        #50;
        pre_frame_de = 1;
        pre_frame_href = 1;
        pre_rgb = 16'h0000; // R=5'b00000, G=6'b000000, B=5'b00000
        #10;
        pre_frame_de = 0;
        pre_frame_href = 0;
        
        // Test case 3: Red pixel (RGB565: 16'hF800)
        #50;
        pre_frame_de = 1;
        pre_frame_href = 1;
        pre_rgb = 16'hF800; // R=5'b11111, G=6'b000000, B=5'b00000
        #10;
        pre_frame_de = 0;
        pre_frame_href = 0;
        
        // Test case 4: Green pixel (RGB565: 16'h07E0)
        #50;
        pre_frame_de = 1;
        pre_frame_href = 1;
        pre_rgb = 16'h07E0; // R=5'b00000, G=6'b111111, B=5'b00000
        #10;
        pre_frame_de = 0;
        pre_frame_href = 0;
        
        // Test case 5: Blue pixel (RGB565: 16'h001F)
        #50;
        pre_frame_de = 1;
        pre_frame_href = 1;
        pre_rgb = 16'h001F; // R=5'b00000, G=6'b000000, B=5'b11111
        #10;
        pre_frame_de = 0;
        pre_frame_href = 0;
        
        // Test case 6: Gray pixel (RGB565: 16'h8410)
        #50;
        pre_frame_de = 1;
        pre_frame_href = 1;
        pre_rgb = 16'h8410; // R=5'b10000, G=6'b100000, B=5'b10000
        #10;
        pre_frame_de = 0;
        pre_frame_href = 0;
        
        // Add more test cases as needed
        #100;
        $finish;
    end
    
    // Monitor the results
    initial begin
        $monitor("At time %t: pre_rgb=%h, post_rgb=%h, Y=%d", 
                 $time, pre_rgb, post_rgb, uut.img_y);
    end
    
endmodule
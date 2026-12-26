`timescale 1 ps / 1 ps
module juge_exsit(
    input           clk,
    input           rst_n,
    input           pre_frame_vsync   ,
    input           pre_frame_href    ,
    input           pre_frame_de      ,
    input  [7:0]    img_y,
    input  [7:0]    img_cb,
    input  [7:0]    img_cr,
    input  [9:0]    max_line_up,
    input  [9:0]    max_line_down,
    input  [9:0]    max_line_left,
    input  [9:0]    max_line_right,

    output          post_frame_vsync,
    output          post_frame_href,
    output          post_frame_de,
    output  [7:0]   post_img_y,
    output  [7:0]   post_img_cb,
    output  [7:0]   post_img_cr,
    output          flag_exist
);

// 行场同步与像素数据延迟1拍对齐输出
reg pre_frame_vsync_d, pre_frame_href_d, pre_frame_de_d;
reg [7:0] img_y_d, img_cb_d, img_cr_d;
wire flag_exist1;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pre_frame_vsync_d <= 0;
        pre_frame_href_d  <= 0;
        pre_frame_de_d    <= 0;
        img_y_d           <= 0;
        img_cb_d          <= 0;
        img_cr_d          <= 0;
    end else begin
        pre_frame_vsync_d <= pre_frame_vsync;
        pre_frame_href_d  <= pre_frame_href;
        pre_frame_de_d    <= pre_frame_de;
        img_y_d           <= img_y;
        img_cb_d          <= img_cb;
        img_cr_d          <= img_cr;
    end
end

assign post_frame_vsync =  pre_frame_vsync ;
assign post_frame_href  =  pre_frame_href  ;
assign post_frame_de    =  pre_frame_de    ;
assign post_img_y       = img_y_d;
assign post_img_cb      = img_cb_d;
assign post_img_cr      = img_cr_d;
assign flag_exist       = flag_exist1;


// 定义参数
parameter THRESHOLD = 200;  // 白色检测阈值
parameter LINE_CNT_WIDTH = 10;
parameter PIXEL_CNT_WIDTH = 11;

// 行计数器和像素计数器
reg [LINE_CNT_WIDTH-1:0] line_cnt;
reg [PIXEL_CNT_WIDTH-1:0] pixel_cnt;

// 延迟寄存器
reg pre_frame_vsync_r;
reg pre_frame_href_r;
reg pre_frame_de_r;
reg [7:0] img_y_r;
reg [7:0] img_cb_r;
reg [7:0] img_cr_r;

// 边框内像素统计
reg [31:0] pixel_sum;
reg [31:0] pixel_count;
reg in_roi;

// 输出寄存器
reg flag_exist_r;
assign flag_exist1 = (max_line_up < max_line_down) &&
                    (max_line_left < max_line_right) &&
                    ((max_line_down - max_line_up) > 10'd16) && 
                    ((max_line_right - max_line_left) > 10'd48);
// 行场信号延迟
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pre_frame_vsync_r <= 1'b0;
        pre_frame_href_r <= 1'b0;
        pre_frame_de_r <= 1'b0;
        img_y_r <= 8'd0;
        img_cb_r <= 8'd0;
        img_cr_r <= 8'd0;
    end else begin
        pre_frame_vsync_r <= pre_frame_vsync;
        pre_frame_href_r <= pre_frame_href;
        pre_frame_de_r <= pre_frame_de;
        img_y_r <= img_y;
        img_cb_r <= img_cb;
        img_cr_r <= img_cr;
    end
end

// 行计数器和像素计数器
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        line_cnt <= {LINE_CNT_WIDTH{1'b0}};
        pixel_cnt <= {PIXEL_CNT_WIDTH{1'b0}};
    end else begin
        if (pre_frame_vsync) begin
            line_cnt <= {LINE_CNT_WIDTH{1'b0}};
            pixel_cnt <= {PIXEL_CNT_WIDTH{1'b0}};
        end else if (pre_frame_href) begin
            if (pre_frame_de) begin
                pixel_cnt <= pixel_cnt + 1'b1;
            end
        end else begin
            line_cnt <= line_cnt + 1'b1;
            pixel_cnt <= {PIXEL_CNT_WIDTH{1'b0}};
        end
    end
end

// ROI区域判断
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        in_roi <= 1'b0;
    end else begin
        if (line_cnt >= max_line_up && line_cnt <= max_line_down &&
            pixel_cnt >= max_line_left && pixel_cnt <= max_line_right) begin
            in_roi <= 1'b1;
        end else begin
            in_roi <= 1'b0;
        end
    end
end

// 像素统计
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pixel_sum <= 32'd0;
        pixel_count <= 32'd0;
    end else begin
        if (pre_frame_vsync) begin
            pixel_sum <= 32'd0;
            pixel_count <= 32'd0;
        end else if (pre_frame_href && pre_frame_de && in_roi) begin
            pixel_sum <= pixel_sum + img_y;
            pixel_count <= pixel_count + 1'b1;
        end
    end
end

// 判断是否存在白色物体
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        flag_exist_r <= 1'b0;
    end else begin
        if (pre_frame_vsync) begin
            if (pixel_count > 0 && (pixel_sum / pixel_count) > THRESHOLD) begin
                flag_exist_r <= 1'b1;
            end else begin
                flag_exist_r <= 1'b0;
            end
        end
    end
end
endmodule

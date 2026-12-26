//`timescale 1ns/1ns
//
//module arm_demo(
//    input   sys_clk,           // 系统时钟
//    input   sys_rst_n,         // 系统复位 (低电平有效)
//    input   exist_flag_red,    // 红色物体存在标志
//    input   exist_flag_green,  // 绿色物体存在标志
//    input   exist_flag_blue,   // 蓝色物体存在标志
//    output  arm_uart           // 舵机控制信号线
//);
//
//// 时钟生成
//wire arm_clk;
//wire locked1;
//
//clk_gen clk_gen_inst(
//    .inclk0 (sys_clk),        // 输入时钟
//    .c0     (),               // 未使用
//    .c1     (),               // 未使用
//    .c2     (),               // 未使用
//    .c3     (arm_clk),        // 33.33MHz时钟（舵机控制）
//    .locked (locked1)         // PLL锁定信号
//);
//
//// 状态定义
//localparam [3:0]
//    STATE_INIT        = 4'd0,  // 初始化状态
//    STATE_WAIT        = 4'd1,  // 等待状态
//    STATE_CRAWL       = 4'd2,  // 夹取操作
//    STATE_AFTER_CRAWL = 4'd3,  // 夹取后操作
//    STATE_REINIT      = 4'd4;  // 重新初始化
//
//reg [3:0] current_state, next_state;
//
//// 舵机角度寄存器
//reg [15:0] data_angle1, data_angle2, data_angle3, data_angle4, data_angle5, data_angle6;
//
//// 舵机角度参数
//localparam
//    AM1_initial = 16'd100,   // 舵机1初始
//    AM2_initial = 16'd500,   // 舵机2初始
//    AM3_initial = 16'd300,   // 舵机3初始
//    AM4_initial = 16'd300,   // 舵机4初始
//    AM5_initial = 16'd700,   // 舵机5初始
//    AM6_initial = 16'd500,   // 舵机6初始
//    
//    AM1_crawl = 16'd100,     // 舵机1夹取
//    AM2_crawl = 16'd500,     // 舵机2夹取
//    AM3_crawl = 16'd300,     // 舵机3夹取
//    AM4_crawl = 16'd60,      // 舵机4夹取
//    AM5_crawl = 16'd250,     // 舵机5夹取
//    AM6_crawl = 16'd460,     // 舵机6夹取
//    
//    AM1_before_crawl = 16'd300,  // 夹到后舵机1
//    AM2_before_crawl = 16'd500,  // 夹到后舵机2
//    AM3_before_crawl = 16'd150,  // 夹到后舵机3
//    AM4_before_crawl = 16'd300,  // 夹到后舵机4
//    AM5_before_crawl = 16'd700,  // 夹到后舵机5
//    AM6_before_crawl = 16'd0;    // 夹到后舵机6
//
//// 控制信号
//reg new_cmd_flag;
//reg [3:0] arm_cmd;
//reg [31:0] delay_counter;
//reg [31:0] delay_target;
//reg delay_active;
//
//// 状态步骤计数器
//reg [3:0] step_counter;
//
//// 状态机
//always @(posedge arm_clk or negedge sys_rst_n) begin
//    if (!sys_rst_n) begin
//        current_state <= STATE_INIT;
//        step_counter <= 0;
//        delay_active <= 0;
//        delay_counter <= 0;
//        delay_target <= 0;
//        new_cmd_flag <= 0;
//        
//        // 初始化舵机角度
//        data_angle1 <= AM1_initial;
//        data_angle2 <= AM2_initial;
//        data_angle3 <= AM3_initial;
//        data_angle4 <= AM4_initial;
//        data_angle5 <= AM5_initial;
//        data_angle6 <= AM6_initial;
//    end else begin
//        // 默认不发送新指令
//        new_cmd_flag <= 0;
//        
//        // 延时处理
//        if (delay_active) begin
//            if (delay_counter < delay_target) begin
//                delay_counter <= delay_counter + 1;
//            end else begin
//                delay_active <= 0;
//                delay_counter <= 0;
//                new_cmd_flag <= 1; // 延时结束发送新指令
//            end
//        end
//        
//        // 状态转移
//        case (current_state)
//            STATE_INIT: begin
//				arm_cmd <= 4'd0 ;
//                if (!delay_active) begin
//                    case (step_counter)
//                        0: begin
//                            data_angle5 <= 16'd700;
//                            delay_target = 1600 * 33333; // 1600ms @ 33.33MHz
//                            delay_active <= 1;
//                            step_counter <= 1;
//                        end
//                        1: begin
//                            data_angle5 <= 16'd700;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 2;
//                        end
//                        2: begin
//                            data_angle4 <= 16'd300;
//                            delay_target = 5500 * 33333; // 5500ms
//                            delay_active <= 1;
//                            step_counter <= 3;
//                        end
//                        3: begin
//                            data_angle3 <= 16'd300;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 4;
//                        end
//                        4: begin
//                            data_angle1 <= 16'd100;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 5;
//                        end
//                        5: begin
//                            data_angle2 <= 16'd500;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 6;
//                        end
//                        6: begin
//                            data_angle6 <= 16'd500;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 0;
//                            current_state <= STATE_WAIT; // 初始化完成，进入等待状态
//                        end
//                    endcase
//                end
//            end
//            
//            STATE_WAIT: begin
//                if (exist_flag_red) begin
//                    current_state <= STATE_CRAWL;
//                    step_counter <= 0;
//                end
//            end
//            
//            STATE_CRAWL: begin
//			arm_cmd <= 4'd2;
//                if (!delay_active) begin
//                    case (step_counter)
//                        0: begin
//                            data_angle4 <= 16'd60;
//                            delay_target = 5200 * 33333; // 5200ms
//                            delay_active <= 1;
//                            step_counter <= 1;
//                        end
//                        1: begin
//                            data_angle5 <= 16'd400;
//                            delay_target = 2000 * 33333; // 2000ms
//                            delay_active <= 1;
//                            step_counter <= 2;
//                        end
//                        2: begin
//                            data_angle5 <= 16'd250;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 3;
//                        end
//                        3: begin
//                            data_angle1 <= 16'd460;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 0;
//                            current_state <= STATE_AFTER_CRAWL; // 夹取完成
//                        end
//                    endcase
//                end
//            end
//            
//            STATE_AFTER_CRAWL: begin
//			arm_cmd <= 4'd3;
//                if (!delay_active) begin
//                    case (step_counter)
//                        0: begin
//                            data_angle5 <= 16'd700;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 1;
//                        end
//                        1: begin
//                            data_angle6 <= 16'd0;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 2;
//                        end
//                        2: begin
//                            data_angle4 <= 16'd300;
//                            delay_target = 5500 * 33333; // 5500ms
//                            delay_active <= 1;
//                            step_counter <= 3;
//                        end
//                        3: begin
//                            data_angle3 <= 16'd150;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 4;
//                        end
//                        4: begin
//                            data_angle1 <= 16'd300;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 5;
//                        end
//                        5: begin
//                            current_state <= STATE_REINIT; // 夹取后操作完成
//                            step_counter <= 0;
//                        end
//                    endcase
//                end
//            end
//            
//            STATE_REINIT: begin
//			arm_cmd <= 4'd1;
//                if (!delay_active) begin
//                    case (step_counter)
//                        0: begin
//                            data_angle5 <= 16'd700;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 1;
//                        end
//                        1: begin
//                            data_angle4 <= 16'd300;
//                            delay_target = 5500 * 33333; // 5500ms
//                            delay_active <= 1;
//                            step_counter <= 2;
//                        end
//                        2: begin
//                            data_angle3 <= 16'd300;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 3;
//                        end
//                        3: begin
//                            data_angle1 <= 16'd100;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 4;
//                        end
//                        4: begin
//                            data_angle2 <= 16'd500;
//                            delay_target = 1000 * 33333; // 1000ms
//                            delay_active <= 1;
//                            step_counter <= 5;
//                        end
//                        5: begin
//                            data_angle6 <= 16'd500;
//                            delay_target = 1600 * 33333; // 1600ms
//                            delay_active <= 1;
//                            step_counter <= 0;
//                            current_state <= STATE_WAIT; // 重新初始化完成
//                        end
//                    endcase
//                end
//            end
//        endcase
//    end
//end
//
//
//// 实例化舵机控制模块
//armpitop arm_controller (
//    .sys_clk       (arm_clk),      // 使用33.33MHz时钟
//    .rst_n         (sys_rst_n),
//    .arm_cmd       (arm_cmd),      // 使用指令类型2
//    .u_txd         (arm_uart),
//    .tcon          (),
//    .new_cmd_flag  (new_cmd_flag),
//    .AM1           (AM1),
//    .AM2           (AM2),
//    .AM3           (AM3),
//    .AM4           (AM4),
//    .AM5           (AM5),
//    .AM6           (AM6),
//    .uart_ten_busy ()
//);
//
//	
//endmodule
//
//
`timescale 1ns/1ns

module arm_ctrl(
    input   sys_clk          ,           // 系统时钟
    input   sys_rst_n        ,         // 系统复位 (低电平有效)
    input   exist_flag_red   ,    // 红色物体存在标志
    input   exist_flag_green ,  // 绿色物体存在标志
    input   exist_flag_blue  ,   // 蓝色物体存在标志
    output  arm_uart           // 舵机控制信号线
);

// 时钟生成
wire arm_clk;
wire locked1;

// 状态定义
localparam [3:0]
    STATE_INIT        = 4'd0,  // 初始化状态
    STATE_WAIT        = 4'd1,  // 等待状态
    STATE_CRAWL       = 4'd2,  // 夹取操作
    STATE_AFTER_CRAWL = 4'd3,  // 夹取后操作
    STATE_REINIT      = 4'd4;  // 重新初始化

reg [3:0] current_state, next_state;

// 舵机角度参数
localparam
    AM1_initial = 16'd100,   // 舵机1初始
    AM2_initial = 16'd500,   // 舵机2初始
    AM3_initial = 16'd300,   // 舵机3初始
    AM4_initial = 16'd300,   // 舵机4初始
    AM5_initial = 16'd700,   // 舵机5初始
    AM6_initial = 16'd500,   // 舵机6初始
    
    AM1_crawl = 16'd100,     // 舵机1夹取
    AM2_crawl = 16'd500,     // 舵机2夹取
    AM3_crawl = 16'd300,     // 舵机3夹取
    AM4_crawl = 16'd60,      // 舵机4夹取
    AM5_crawl = 16'd250,     // 舵机5夹取
    AM6_crawl = 16'd460,     // 舵机6夹取
    
    AM1_before_crawl = 16'd300,  // 夹到后舵机1
    AM2_before_crawl = 16'd500,  // 夹到后舵机2
    AM3_before_crawl = 16'd150,  // 夹到后舵机3
    AM4_before_crawl = 16'd300,  // 夹到后舵机4
    AM5_before_crawl = 16'd700,  // 夹到后舵机5
    AM6_before_crawl = 16'd0;    // 夹到后舵机6

// 控制信号
reg new_cmd_flag;
reg [3:0] arm_cmd;
reg [31:0] delay_counter;
reg [31:0] delay_target;
reg delay_active;

// 状态步骤计数器
reg [3:0] step_counter;

// 平滑移动控制
reg [15:0] target_angle1, target_angle2, target_angle3, target_angle4, target_angle5, target_angle6;
reg [15:0] current_angle1, current_angle2, current_angle3, current_angle4, current_angle5, current_angle6;
reg [15:0] step_size = 1;  // 角度变化步长
reg [31:0] move_interval = 33333;  // 10ms移动间隔
reg [31:0] move_counter;
wire  move_active = 1'b1;

//------------------------------------------
// 10 ms 时钟产生器
// arm_clk = 33.33 MHz (T = 30 ns)
// 目标周期 = 10 ms → 半周期 = 5 ms
// 需要计数：5 ms / 30 ns ≈ 166 667
//------------------------------------------
reg [17:0] cnt;          // 166 667 ≥ 2^17，需 18 位
reg        counter_clk;

localparam HALF_CNT = 32'd33333333;   // 1000 ms 对应的时钟数
///锁存存在信号，红色信号存在1s则锁存
always @(posedge arm_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        cnt         <= 18'd0;
        counter_clk <= 1'b0;
    end
    else begin
		
		if(exist_flag_red) begin
		counter_clk <=1'b0;
        if (cnt == HALF_CNT - 1'b1) begin
            cnt         <= 18'd0;
            counter_clk <= 1'b1;   // 翻转
			red_flag <= 1'b1;
        end
        else begin
            cnt <= cnt + 1'b1;
			
        end
		end
    end
end

// 角度更新逻辑（单always块避免多驱动）
always @(posedge arm_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        // 复位角度
        current_angle1 <= AM1_initial;
        current_angle2 <= AM2_initial;
        current_angle3 <= AM3_initial;
        current_angle4 <= AM4_initial;
        current_angle5 <= AM5_initial;
        current_angle6 <= AM6_initial;
        
        // 复位控制信号
//        move_active <= 0;
        move_counter <= 0;
    end else begin
        // 角度渐变处理
		new_cmd_flag <= 1'b0;
        if ( move_active) begin
            if (move_counter < 32'd333333) begin
                move_counter <= move_counter + 1;
				
            end else begin
                move_counter <= 0;
                new_cmd_flag <= 1'b1 ;
                // 舵机1角度渐变
                if (current_angle1 < target_angle1) begin
                    current_angle1 <= (current_angle1 + step_size > target_angle1) ? 
                                     target_angle1 : current_angle1 + step_size;
                end else if (current_angle1 > target_angle1) begin
                    current_angle1 <= (current_angle1 - step_size < target_angle1) ? 
                                     target_angle1 : current_angle1 - step_size;
                end
                else if(current_angle1 == target_angle1) current_angle1= target_angle1;
                // 舵机2角度渐变（类似处理）
                if (current_angle2 < target_angle2) begin
                    current_angle2 <= (current_angle2 + step_size > target_angle2) ? 
                                     target_angle2 : current_angle2 + step_size;
                end else if (current_angle2 > target_angle2) begin
                    current_angle2 <= (current_angle2 - step_size < target_angle2) ? 
                                     target_angle2 : current_angle2 - step_size;
                end
                  else if(current_angle2 == target_angle2) current_angle2= target_angle2;
                // 舵机3角度渐变（类似处理）
                if (current_angle3 < target_angle3) begin
                    current_angle3 <= (current_angle3 + step_size > target_angle3) ? 
                                     target_angle3 : current_angle3 + step_size;
                end else if (current_angle3 > target_angle3) begin
                    current_angle3 <= (current_angle3 - step_size < target_angle3) ? 
                                     target_angle3 : current_angle3 - step_size;
                end
                            else if(current_angle3 == target_angle3) current_angle3= target_angle3;
                // 舵机4角度渐变（类似处理）
                if (current_angle4 < target_angle4) begin
                    current_angle4 <= (current_angle4 + step_size > target_angle4) ? 
                                     target_angle4 : current_angle4 + step_size;
                end else if (current_angle4 > target_angle4) begin
                    current_angle4 <= (current_angle4 - step_size < target_angle4) ? 
                                     target_angle4 : current_angle4 - step_size;
                end
                            else if(current_angle4 == target_angle4) current_angle4 = target_angle4;
                // 舵机5角度渐变（类似处理）
                if (current_angle5 < target_angle5) begin
                    current_angle5 <= (current_angle5 + step_size > target_angle5) ? 
                                     target_angle5 : current_angle5 + step_size;
                end else if (current_angle5 > target_angle5) begin
                    current_angle5 <= (current_angle5 - step_size < target_angle5) ? 
                                     target_angle5 : current_angle5 - step_size;
                end
               else if(current_angle5 == target_angle5) current_angle5= target_angle5;             
                // 舵机6角度渐变（类似处理）
                if (current_angle6 < target_angle6) begin
                    current_angle6 <= (current_angle6 + step_size > target_angle6) ? 
                                     target_angle6 : current_angle6 + step_size;
                end else if (current_angle6 > target_angle6) begin
                    current_angle6 <= (current_angle6 - step_size < target_angle6) ? 
                                     target_angle6 : current_angle6 - step_size;
                end
				            else if(current_angle6 == target_angle6)  current_angle6= target_angle6;
            end
        end
    end
end





// 状态机（使用平滑移动后的角度）
always @(posedge arm_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        current_state <= STATE_INIT;
        step_counter <= 0;
        delay_active <= 0;
        delay_counter <= 0;
        delay_target <= 0;
//        new_cmd_flag <= 0;
        
        // 初始化目标角度
        target_angle1 <= AM1_initial;
        target_angle2 <= AM2_initial;
        target_angle3 <= AM3_initial;
        target_angle4 <= AM4_initial;
        target_angle5 <= AM5_initial;
        target_angle6 <= AM6_initial;
//        move_active <= 1;  // 激活平滑移动
    end else begin
        // 默认不发送新指令
//        new_cmd_flag <= 0;
//       if(red_flag) begin 
        // 延时处理
        if (delay_active) begin
            if (delay_counter < delay_target) begin
                delay_counter <= delay_counter + 1;
            end else begin
                delay_active <= 0;
                delay_counter <= 0;
//                new_cmd_flag <= 1; // 延时结束发送新指令
            end
        end
        
        // 状态转移
        case (current_state)
            STATE_INIT: begin
                arm_cmd <= 4'd0;
                if (!delay_active) begin
                    case (step_counter)
                        0: begin
                            // 设置目标角度并激活平滑移动
                            target_angle5 <= 16'd700;
//                            move_active <= 1;
                            delay_target = 1400 * 33333; // 等待移动完成 33333 1ms
                            delay_active <= 1;
                            step_counter <= 1;
                        end
                        1: begin
                            target_angle5 <= 16'd700;
//                            move_active <= 1;
                            delay_target = 10 * 33333;
                            delay_active <= 1;
                            step_counter <= 2;
                        end
                        2: begin
                            target_angle4 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 1400 * 33333;
                            delay_active <= 1;
                            step_counter <= 3;
                        end
                        3: begin
                            target_angle3 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 1400 * 33333;
                            delay_active <= 1;
                            step_counter <= 4;
                        end
                        4: begin
                            target_angle1 <= 16'd100;
//                            move_active <= 1;
                            delay_target = 1400 * 33333;
                            delay_active <= 1;
                            step_counter <= 5;
                        end
                        5: begin
                            target_angle2 <= 16'd500;
//                            move_active <= 1;
                            delay_target = 1500 * 33333;
                            delay_active <= 1;
                            step_counter <= 6;
                        end
                        6: begin
                            target_angle6 <= 16'd500;
//                            move_active <= 1;
                            delay_target = 1400 * 33333;
                            delay_active <= 1;
                            step_counter <= 0;
                            current_state <= STATE_WAIT; // 初始化完成
                        end
                    endcase
                end
            end
            
            STATE_WAIT: begin
//                if (exist_flag_red) begin
					if(exist_flag_red) begin 
                    current_state <= STATE_CRAWL;
                    step_counter <= 0;
                end
            end
            
            STATE_CRAWL: begin
                arm_cmd <= 4'd1;
				red_flag <= 0;
                if (!delay_active) begin
                    case (step_counter)
                        0: begin
                            target_angle4 <= 16'd180;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 1;
                        end
						1:begin
							  target_angle4 <= 16'd60;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 2;
							end
                        2: begin
                            target_angle5 <= 16'd550;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 3;
                        end
					  3: begin
                            target_angle5 <= 16'd400;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 4;
                        end
                        4: begin
                            target_angle5 <= 16'd250;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 5;
                        end
					  5: begin
                            target_angle1 <= 16'd250;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 6;
						end
                        6: begin
                            target_angle1 <= 16'd460;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 0;
                            current_state <= STATE_AFTER_CRAWL;
							red_flag <= 0;
                        end
                    endcase
                end
            end
            
            STATE_AFTER_CRAWL: begin
                arm_cmd <= 4'd1;
                if (!delay_active) begin
                    case (step_counter)
                        0: begin
                            target_angle5 <= 16'd350;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 1;
                        end
				  1: begin
                            target_angle5 <= 16'd450;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 2;
                        end
				    2: begin
                            target_angle5 <= 16'd700;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 3;
                        end
				 3: begin
                            target_angle6 <= 16'd250;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 4;
							end
                        4: begin
                            target_angle6 <= 16'd0;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 5;
                        end
					5: begin
                            target_angle4 <= 16'd180;
//                            move_active <= 1;
                            delay_target = 700 * 33333;
                            delay_active <= 1;
                            step_counter <= 6;
                        end
                        6: begin
                            target_angle4 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 7;
                        end
                        7: begin
                            target_angle3 <= 16'd150;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 8;
                        end
                        8: begin
                            target_angle1 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 9;
//							 current_state <= STATE_REINIT;
                        end
                        9: begin
                            target_angle1 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 10;
                        end
					10: begin
                            target_angle5 <= 16'd700;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 11;
							
                        end
                       11: begin
                            target_angle4 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 12;
                        end
                        12: begin
                            target_angle3 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 13;
                        end
				  13: begin
                            target_angle1 <= 16'd200;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 14;
                        end
                        14: begin
                            target_angle1 <= 16'd100;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 15;
                        end
                        15: begin
                            target_angle2 <= 16'd500;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 16;
                        end
					 16: begin
                            target_angle6 <= 16'd250;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 17;
							end
                        17: begin
                            target_angle6 <= 16'd500;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 0;
                            current_state <= STATE_INIT;
							red_flag <= 0 ;
                        end
						
                    endcase
                end
            end
            
            STATE_REINIT: begin
                arm_cmd <= 4'd1;
                if (!delay_active) begin
                    case (step_counter)
                        0: begin
                            target_angle5 <= 16'd700;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 1;
							
                        end
                        1: begin
                            target_angle4 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 2;
                        end
                        2: begin
                            target_angle3 <= 16'd300;
//                            move_active <= 1;
                            delay_target = 500 * 33333;
                            delay_active <= 1;
                            step_counter <= 3;
                        end
				  3: begin
                            target_angle1 <= 16'd200;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 4;
                        end
                        4: begin
                            target_angle1 <= 16'd100;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 5;
                        end
                        5: begin
                            target_angle2 <= 16'd500;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 6;
                        end
					 6: begin
                            target_angle6 <= 16'd250;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 7;
							end
                        7: begin
                            target_angle6 <= 16'd500;
//                            move_active <= 1;
                            delay_target = 600 * 33333;
                            delay_active <= 1;
                            step_counter <= 0;
                            current_state <= STATE_INIT;
                        end
                    endcase
                end
            end
        endcase
//    end
	end
end
reg red_flag ;
// 实例化舵机控制模块
armpitop arm_controller (
    .sys_clk       (arm_clk),      // 使用33.33MHz时钟
    .rst_n         (sys_rst_n),
    .arm_cmd       (arm_cmd),      // 使用指令类型2
    .u_txd         (arm_uart),
    .tcon          (),
    .new_cmd_flag  (new_cmd_flag),
    .AM1           (current_angle1),
    .AM2           (current_angle2),
    .AM3           (current_angle3),
    .AM4           (current_angle4),
    .AM5           (current_angle5),
    .AM6           (current_angle6),
    .uart_ten_busy ()
);

endmodule
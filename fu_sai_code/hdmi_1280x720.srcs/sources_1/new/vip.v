`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
 module vip( 
     //module clock 
     input           clk         ,   // 时钟信号 
     input           rst_n        ,   // 复位信号（低有效） 
  
//     //图像处理前的数据接口 
     input           pre_frame_vsync, 
     input           pre_frame_href , 
     input           pre_frame_de   , 
     input    [15:0] pre_rgb        , 
  output   [15:0] wide , 
  output    tx_flag   ,
  output   led_flag   ,
  output    flag_red   ,
  output    flag_green ,
  output    flag_blue  ,
  output    flag_yellow ,
  output   detect     ,
     //图像处理后的数据接口 
    output          post_frame_vsync,  // 场同步信号 
    output          post_frame_href ,  // 行同步信号 
     output          post_frame_de   ,  // 数据输入使能 
     output   [15:0] post_rgb           // RGB565颜色数据 
 ); 
  /////直方图均衡化，亮度低时使用
  histogram_equ histogram_equ_inst(
  .clk              (   clk                        ),         
  .rst_n            (   rst_n                      ),         
  .per_frame_vsync  (   pre_frame_vsync            ),       
  .per_frame_href   (   pre_frame_href             ),       
  .per_frame_clken  (   pre_frame_de               ),       
.  per_img_Y        (   pre_rgb                    ),       
  . post_frame_vsync(   histogram_post_frame_vsync ),
  . post_frame_href (   histogram_post_frame_href  ),
  . post_frame_clken(   histogram_post_frame_clken ),
  . post_img_Y      (   histogram_post_img_Y       )
);
wire histogram_post_frame_vsync  ;
wire histogram_post_frame_href   ;
wire histogram_post_frame_clken  ;
wire [7:0] histogram_post_img_Y        ;
  
  wire [15:0] monoc_rgb;

 wire post_frame_vsync_d;
 wire post_frame_href_d ;
 wire post_frame_de_d   ;
  wire[ 7:0]img_y; 
  wire [7:0] img_cb;
  wire [7:0] img_cr;
 
 wire [15:0] gray_data;
 wire [15:0] face_data;
class class_rgb(
. clk             (  clk      ), 
. rst_n           ( rst_n     ),
.per_frame_vsync  ( pre_frame_vsync ),
.per_frame_href   ( pre_frame_href  ),
.per_frame_clken  ( pre_frame_de    ),
.per_frame_rgb    (      pre_rgb      ),
. plate_boarder_up 	          (    10'd200            ),
. plate_boarder_down	       (   10'd700            ),      
. plate_boarder_left           (   10'd200            ),      
. plate_boarder_right          (   10'd1000            ),      
  .plate_exist_flag            (    1'b1           ),
 .post_frame_vsync (  class_post_frame_vsync ),
 .post_frame_href (   class_post_frame_href  ),
 .post_frame_clken(   class_post_frame_clken ),
 .post_frame_rgb  (    class_post_frame_rgb  )
);
wire           class_post_frame_vsync;
wire           class_post_frame_href ;
wire           class_post_frame_clken;
wire [15:0]      class_post_frame_rgb  ;
// assign post_frame_vsync = class_post_frame_vsync ; 
// assign post_frame_href  = class_post_frame_href  ; 
// assign  post_frame_de   = class_post_frame_clken ; 
// assign         post_rgb =   class_post_frame_rgb    ;  

RGB_to_hsv RGB_HSV(
 .clk    (  clk                             ),
 .reset_n(  rst_n                           ),
 .vs     (  class_post_frame_vsync      ),
 .hs     (  class_post_frame_href       ),
 .de     (  class_post_frame_clken      ),
 .rgb_r  (  {class_post_frame_rgb[15:11],3'd0 }),
 .rgb_g  (  {class_post_frame_rgb [10:5],2'd0  }),
 .rgb_b  (  {class_post_frame_rgb [4:0  ],3'd0 }),
 .hsv_vs (     hsv_post_frame_vsync   ),
 .hsv_hs (  hsv_post_frame_href       ),
 .hsv_de (  hsv_post_frame_de         ),
 .hsv_h  (  hsv_h      ),
 .hsv_s  (  hsv_s      ),
 
 .gray_data(gray_data1),
 .face_data(face_data1),
 .hsv_data(hsv_data   ),
 
 .blue_counter(counter_blue),
 .green_counter(counter_green),
 .red_counter(counter_red),
//.  exist_flag_red  ( exist_flag_red  ),
//.  exist_flag_green( exist_flag_green),
//.  exist_flag_blue ( exist_flag_blue ),
 .hsv_v  (  hsv_v      )
 );
wire [8:0] hsv_h ;
wire [8:0] hsv_s ;
wire [7:0] hsv_v ;
 
 wire [15:0] gray_data1;
 wire [15:0] face_data1;
 wire  hsv_post_frame_vsync ;
 wire  hsv_post_frame_href  ;   
 wire  hsv_post_frame_de    ;   
 wire [15:0] hsv_data;
wire [11:0] counter_blue ;
wire [11:0] counter_green;
wire [11:0] counter_red  ;
// assign post_frame_vsync =  hsv_post_frame_vsync ; 
// assign post_frame_href  =  hsv_post_frame_href  ; 
// assign  post_frame_de   =  hsv_post_frame_de    ; 
// assign post_rgb =  hsv_data;   
juge_counter juge_cloro(
.   clk    (  clk                             ),        
.  rst_n   (  rst_n                           ),        
.per_frame_vsync ( hsv_post_frame_vsync    ),
.per_frame_href  ( hsv_post_frame_href     ),
.per_frame_clken ( hsv_post_frame_de       ),
.  per_frame_rgb  ( hsv_data            ),
. post_frame_vsync (counter_post_frame_vsync ) ,
. post_frame_href  (counter_post_frame_href  ) ,
. post_frame_clken (counter_post_frame_clken ) ,
. post_frame_rgb    (post_counter_rgb         ) ,
. exist_flag_red   (exist_flag_red         ),
. exist_flag_green (exist_flag_green       ),
. exist_flag_blue  (exist_flag_blue        ),
.exist_flag_cyan   (exist_flag_cyan    ),
.red_pix ( red_pix )                     ,
.exist_flag_yellow (exist_flag_yellow  )
);
wire counter_post_frame_vsync ;
wire counter_post_frame_href  ;
wire counter_post_frame_clken ;
wire [15:0] red_pix ;
//assign wide = red_pix ;
 //中值滤波模块
 wire [15:0]post_counter_rgb   ;
 vip_gray_median_filter  midian_filter
 (
 
 .clk                  (clk                  )           ,  
 .rst_n                (rst_n                )            , 
 .pre_frame_vsync      (hsv_post_frame_vsync  )       , 
 .pre_frame_href       (hsv_post_frame_href   )       ,  
 .pre_frame_clken      (hsv_post_frame_de     )       , 
 .pre_img_y            (face_data1            )       ,       
 . pos_frame_vsync (pos_frame_vsync_2        )            ,
 . pos_frame_href  (pos_frame_href_2         )           , 
 . pos_frame_clken (pos_frame_clken_2        )               ,
 . pos_img_y       (pos_img_y_2              )         
 );
  wire             pos_frame_vsync_2    ;
 wire              pos_frame_href_2     ;
 wire              pos_frame_clken_2    ;
 wire [7:0]        pos_img_y_2          ;      //注意数据位宽
// assign post_frame_vsync = pos_frame_vsync_2 ; 
// assign post_frame_href  = pos_frame_href_2  ; 
// assign  post_frame_de   = pos_frame_clken_2 ; 
// assign post_rgb = {pos_img_y_2[7:3], pos_img_y_2[7:2], pos_img_y_2[7:3]};         
////  
   //二值化模块 
 binarization  u_binarization( 
     .clk         (clk), 
     .rst_n       (rst_n), 
     //图像处理前的数据接口      
     .ycbcr_vsync (pos_frame_vsync_2), 
     .ycbcr_href  (pos_frame_href_2 ), 
     .ycbcr_de    (pos_frame_clken_2 ), 
     .luminance   (pos_img_y_2       ), 
     //图像处理后的数据接口      
     .post_vsync  (post_frame_vsync_3), 
     .post_href   (post_frame_href_3 ), 
     .post_de     ( post_frame_de_3  ), 
     .monoc       ( monoc          )      //二值化后的数据 
 ); 
 wire post_frame_vsync_3;
 wire post_frame_href_3 ;
 wire post_frame_de_3   ;
 wire monoc;
//// assign post_frame_vsync = post_frame_vsync_3 ; 
//// assign post_frame_href  = post_frame_href_3  ; 
//// assign post_frame_de   =  post_frame_de_3    ; 
//// assign post_rgb = {16{monoc}};          
 
 Erosion_Detector  erosion(
 .clk              (   clk                 )          ,              
 .rst_n            (    rst_n               )         ,            
 .per_frame_vsync  (  post_frame_vsync_3  )        ,  
 .per_frame_href   (  post_frame_href_3   )          ,   
 .per_frame_clken  (   post_frame_de_3    )           ,  
 .per_img_Y        ( {8{monoc} }           )        ,        
 .post_frame_vsync  (post_frame_vsync_erosion )        , 
 .post_frame_href   ( post_frame_href_erosion )       ,  
 .post_frame_clken  (post_frame_clken_erosion )       , 
 .post_img_Y        (      post_img_Y_erosion )
 );
 wire      post_frame_vsync_erosion ;
 wire       post_frame_href_erosion  ;
 wire      post_frame_clken_erosion ;
 wire [7:0]      post_img_Y_erosion  ;     
//  assign post_frame_vsync = post_frame_vsync_erosion  ; 
// assign post_frame_href  =   post_frame_href_erosion  ; 
// assign post_frame_de   =   post_frame_clken_erosion  ; 
// assign post_rgb = {16{ post_img_Y_erosion }};         
//  
 
 sobel_detector sobel(
.		clk                (   clk                 )   ,  				//cmos video pixel clock
.		rst_n              (    rst_n               ) ,				//global reset
.		per_frame_vsync    ( post_frame_vsync_erosion ) ,	//Prepared Image data vsync valid signal
.		per_frame_href     (  post_frame_href_erosion )   ,		//Prepared Image data href vaild  signal
.		per_frame_clken    ( post_frame_clken_erosion )   ,	//Prepared Image data output/capture enable clock
.		per_img_Y		   (       post_img_Y_erosion    )  ,  //Prepared Image brightness input
.		post_frame_vsync   (  post_frame_vsync_sobel )      ,	//Processed Image data vsync valid signal
.		post_frame_href    (  post_frame_href_sobel  )  ,	//Processed Image data href vaild  signal
.		post_frame_clken   (  post_frame_de_sobel    )    ,	//Processed Image data output/capture enable clock
.		post_img_Bit       (  post_img_Bit_sobel     )   ,		//修改：改为1位输出，1表示边缘，0表示非边缘
.		Sobel_Threshold		(  128                  )          //Sobel Threshold for image edge detect
//.       result              (result                 )
);
wire [3:0] result ;
wire  post_frame_vsync_sobel ;
wire  post_frame_href_sobel  ;
wire  post_frame_de_sobel    ;
wire  post_img_Bit_sobel     ;
//  assign post_frame_vsync = post_frame_vsync_sobel ; 
// assign post_frame_href  =  post_frame_href_sobel  ; 
// assign post_frame_de   =   post_frame_de_sobel    ; 
// assign post_rgb = {16{ post_img_Bit_sobel  }};         
//// 
counter_pix  pix_counter(
.clk             (clk             ),
.rst_n           (rst_n           ),
.per_frame_vsync ( post_frame_vsync_sobel ),
.per_frame_href  ( post_frame_href_sobel  ),
.per_frame_clken ( post_frame_de_sobel    ),
.post_img_Bit    ( post_img_Bit_sobel     ),
.post_frame_vsync(pix_post_frame_vsync),
.post_frame_href (pix_post_frame_href ),
.post_frame_clken(pix_post_frame_clken),
.       result              (result                 ),
.num_pix_usart   (num_pix_usart )
);
wire pix_post_frame_vsync ;
wire pix_post_frame_href  ;
wire pix_post_frame_clken ;
wire [15:0] num_pix_usart ;
assign exist_flag_ban  = result[3] && is_plate&& exist_flag_blue ;
assign exist_flag_xin  = result[2] && is_plate&& exist_flag_blue ;
assign exist_flag_jing = result[1]  && is_plate && exist_flag_green ;
assign exist_flag_fang = result[0] && is_plate && (!exist_flag_blue);
//assign wide = num_pix_usart;           && is_plate 
dilation_detector uut_dilation(
 .clk             (   clk                 )           ,  			
 .rst_n           (    rst_n               )          ,			         
 .per_frame_vsync (post_frame_vsync_sobel  )          ,
 .per_frame_href  (post_frame_href_sobel   )         ,	
 .per_frame_clken ( post_frame_de_sobel    )         ,
 .per_img_Bit      (    post_img_Bit_sobel   )        ,	           
 .post_frame_vsync( post_frame_vsync_dilation )      ,
 .post_frame_href ( post_frame_href_dilation  )      ,
 .post_frame_clken( post_frame_clken_dilation )       ,
 .post_img_Bit	  ( post_img_Bit_dilation     )      
 );
 wire    post_frame_vsync_dilation   ;
 wire    post_frame_href_dilation    ;
 wire    post_frame_clken_dilation   ;
 wire    post_img_Bit_dilation        ; 
// assign  post_frame_vsync=    post_frame_vsync_dilation;
// assign  post_frame_href =    post_frame_href_dilation ;
// assign   post_frame_de  =    post_frame_clken_dilation;
// assign   post_rgb       =    {16{ post_img_Bit_dilation }}  ;
 
 
 
 
 
// 水平投影模块实例化
wire post_frame_vsync_horizon;
wire post_frame_href_horizon;
wire post_frame_clken_horizon;
wire post_img_Bit_horizon;
wire [9:0] max_line_up;
wire [9:0] max_line_down;

horizon_projection #(
    .IMG_HDISP(1280),
    .IMG_VDISP(720)
) horizon_inst(
    .clk                (clk),
    .rst_n              (rst_n),
    .per_frame_vsync    (post_frame_vsync_dilation ),
    .per_frame_href     (post_frame_href_dilation  ),
    .per_frame_clken    (post_frame_clken_dilation ),
    .per_img_Bit        (post_img_Bit_dilation     ),
    .post_frame_vsync   (post_frame_vsync_horizon),
    .post_frame_href    (post_frame_href_horizon),
    .post_frame_clken   (post_frame_clken_horizon),
    .post_img_Bit       (post_img_Bit_horizon),
    .max_line_up        (max_line_up),
    .max_line_down      (max_line_down),
    .horizon_start      (11'd50),        // 可根据需要调整
    .horizon_end        (11'd1980)      // 可根据需要调整
);

// 垂直投影模块实例化
wire post_frame_vsync_vertical;
wire post_frame_href_vertical;
wire post_frame_clken_vertical;
wire post_img_Bit_vertical;
wire [9:0] max_line_left;
wire [9:0] max_line_right;

vertical_projection #(
    .IMG_HDISP(1280),
    .IMG_VDISP(720)
) vertical_inst(
    .clk                (clk),
    .rst_n              (rst_n),
    .per_frame_vsync    (post_frame_vsync_dilation  ),
    .per_frame_href     (post_frame_href_dilation   ),
    .per_frame_clken    (post_frame_clken_dilation  ),
    .per_img_Bit        (post_img_Bit_dilation      ),
    .post_frame_vsync   (post_frame_vsync_vertical),
    .post_frame_href    (post_frame_href_vertical ),
    .post_frame_clken   (post_frame_clken_vertical),
    .post_img_Bit       (post_img_Bit_vertical),
    .max_line_left      (max_line_left),
    .max_line_right     (max_line_right),
    .vertical_start     (10'd50),        // 可根据需要调整
    .vertical_end       (10'd1020)      // 可根据需要调整
);

juge_exsit juge(
. clk               ( clk         ),          
. rst_n             ( rst_n       ),
. pre_frame_vsync   (  post_frame_vsync_vertical),
. pre_frame_href    (  post_frame_href_vertical ),
. pre_frame_de      (  post_frame_clken_vertical),
.  img_y            (  img_y                    ),
.  img_cb           (  img_cb                   ),
.  img_cr           (  img_cr                   ) ,
. max_line_up       (  max_line_up               ),
. max_line_down     (  max_line_down             ),
. max_line_left     (  max_line_left             ),
. max_line_right    (  max_line_right            ),
. post_frame_vsync  (   juge_post_frame_vsync    ),
. post_frame_href   (   juge_post_frame_href     ),
. post_frame_de     (   juge_post_frame_de       ),
. post_img_y        (   juge_post_img_y          ),
. post_img_cb       (   juge_post_img_cb         ),
. post_img_cr       (   juge_post_img_cr         )
//. flag_exist        (   plate_exist_flag          )
);
wire         juge_post_frame_vsync ;
wire         juge_post_frame_href  ;
wire         juge_post_frame_de    ;
wire [7:0]   juge_post_img_y       ;
wire [7:0]   juge_post_img_cb      ;
wire [7:0]   juge_post_img_cr      ;
wire         plate_exist_flag       ;
assign plate_exist_flag = (max_line_up < max_line_down) &&
                    (max_line_left < max_line_right) &&
                    ((max_line_down - max_line_up) > 10'd16) && 
                    ((max_line_right - max_line_left) > 10'd48);
add_plate_boarder #(
    .IMG_HDISP(1280),
    .IMG_VDISP(720),
    .BOARD_WIDTH(5)
) boarder_inst(
    .clk                (clk),
    .rst_n              (rst_n),
    .per_frame_vsync    (pre_frame_vsync ),
    .per_frame_href     (pre_frame_href  ),
    .per_frame_clken    (pre_frame_de    ),
    .per_frame_rgb      (pre_rgb            ),    // 输入RGB值，可根据需要修改
    .plate_boarder_up   (max_line_up   ),
    .plate_boarder_down (max_line_down ),
    .plate_boarder_left (max_line_left ),
    .plate_boarder_right(max_line_right),
    .plate_exist_flag   (plate_exist_flag),        // 假设总是存在
    .post_frame_vsync   (post_frame_vsync_boarder),
    .post_frame_href    (post_frame_href_boarder),
    .post_frame_clken   (post_frame_clken_boarder),
    .post_frame_rgb     (post_frame_rgb_boarder)
);
 // 绘制边框模块实例化
wire        post_frame_vsync_boarder ;
wire        post_frame_href_boarder  ;
wire        post_frame_clken_boarder ;
wire [15:0] post_frame_rgb_boarder   ;
//assign post_frame_vsync =post_frame_vsync_boarder;
//assign post_frame_href  =post_frame_href_boarder ;
//assign  post_frame_de   =post_frame_clken_boarder;
//assign  post_rgb        =post_frame_rgb_boarder  ; 

wire  exist_flag_red  ;
 wire exist_flag_green;
 wire exist_flag_blue ;
 wire exist_flag_cyan    ;
 wire exist_flag_yellow  ;
 assign is_plate = ((max_line_down - max_line_up) > 10'd10) && ((max_line_right -  max_line_left ) > 10'd10 ) ;
                   
                  

  add_char add_char_d(
  .clk             ( clk                      ), 
  .rst_n           ( rst_n                    ),
  .pre_frame_vsync ( post_frame_vsync_boarder  ),
  .pre_frame_href  ( post_frame_href_boarder   ),
  .pre_frame_de    ( post_frame_clken_boarder  ),
  .pre_rgb         ( post_frame_rgb_boarder    ),
//  .exist_flag      (plate_exist_flag          ),
  .exist_flag_red  ( exist_flag_red   &&  is_plate     ),     ///exist_flag_red   &&  is_plate           
  .exist_flag_green( exist_flag_green &&  is_plate    )    ,      ///exist_flag_green &&  is_plate           
  .exist_flag_blue ( exist_flag_blue  &&  is_plate      ), //  ///exist_flag_blue  &&  is_plate          
  .exist_flag_cyan  (exist_flag_cyan  &&  is_plate    ),    /// exist_flag_cyan  &&  is_plate          
  .exist_flag_yellow(exist_flag_yellow && is_plate  ),   ////exist_flag_yellow && is_plate        
  
  .plate_boarder_up   (10'd200      ),
  .plate_boarder_down (10'd500   ),
  .plate_boarder_left (10'd300   ),
  .plate_boarder_right(10'd900    ),
  .post_frame_vsync   ( add_char_post_frame_vsync),
  .post_frame_href    ( add_char_post_frame_href ),
  .post_frame_de      ( add_char_post_frame_de   ),
  .post_rgb           ( add_char_post_rgb        )
 );
// wire       plate_exist_flag   


   
 wire       add_char_post_frame_vsync;
 wire       add_char_post_frame_href ;
 wire       add_char_post_frame_de   ;
 wire[15:0] add_char_post_rgb        ;  
// 
//assign      post_frame_vsync =add_char_post_frame_vsync;
//assign      post_frame_href  =add_char_post_frame_href ;
//assign      post_frame_de   =add_char_post_frame_de   ;
//assign      post_rgb        =add_char_post_rgb        ;
//
  char_shape shape_char(
  .clk             ( clk                      ), 
  .rst_n           ( rst_n                    ),
  .pre_frame_vsync ( add_char_post_frame_vsync  ),
  .pre_frame_href  ( add_char_post_frame_href   ),
  .pre_frame_de    ( add_char_post_frame_de     ),
  .pre_rgb         ( add_char_post_rgb          ),
//  .exist_flag      (plate_exist_flag          ),
  .exist_flag_ban  (exist_flag_ban       ),     ///exist_flag_red   &&  is_plate           
  .exist_flag_xin  (exist_flag_xin       ),      ///exist_flag_green &&  is_plate           
  .exist_flag_jing (exist_flag_jing      ), //  ///exist_flag_blue  &&  is_plate             
  .exist_flag_fang (exist_flag_fang      ),    ////exist_flag_yellow && is_plate        
  .exist_flag_yuan (      ),    /// exist_flag_cyan  &&  is_plate  
  .plate_boarder_up   (10'd200   ),
  .plate_boarder_down ( 10'd500     ),
  .plate_boarder_left ( 10'd400    ),
  .plate_boarder_right(10'd1000   ),
  .post_frame_vsync   ( add_shape_post_frame_vsync),
  .post_frame_href    ( add_shape_post_frame_href ),
  .post_frame_de      ( add_shape_post_frame_de   ),
  .post_rgb           ( add_shape_post_rgb        )
 );
//

//wire [7:0]  wide_r = wide+4'd3   ;
shu_zi_char shuzi_char(

 .  clk              ( clk                      ),    
 .  rst_n            ( rst_n                    ),    
 .  pre_frame_vsync  ( add_shape_post_frame_vsync)  ,
 .  pre_frame_href   ( add_shape_post_frame_href )  ,
 .  pre_frame_de     ( add_shape_post_frame_de   )  ,
 .  pre_rgb          ( add_shape_post_rgb        )  ,
 .  wide              (wide                    )  , 
 . plate_boarder_up   (10'd200   ),
 . plate_boarder_down ( 10'd500     ),
 . plate_boarder_left ( 10'd600    ),
 . plate_boarder_right(10'd1200   ),
 . post_frame_vsync    (shu_zi_post_frame_vsync ),
 . post_frame_href     (shu_zi_post_frame_href  ),
 . post_frame_de       (shu_zi_post_frame_de    ),
 . post_rgb            (shu_zi_post_rgb         )
);

wire        shu_zi_post_frame_vsync  ;
wire        shu_zi_post_frame_href   ;
wire        shu_zi_post_frame_de     ;
wire [15:0] shu_zi_post_rgb          ;


 wire       add_shape_post_frame_vsync;
 wire       add_shape_post_frame_href ;
 wire       add_shape_post_frame_de   ;
 wire[15:0] add_shape_post_rgb        ;  
 wire exist_flag_ban   ;
 wire exist_flag_xin   ;
 wire exist_flag_jing  ;
 wire exist_flag_yuan  ;
 wire exist_flag_fang  ;
 
assign      post_frame_vsync =shu_zi_post_frame_vsync ;
assign      post_frame_href  =shu_zi_post_frame_href  ;
assign      post_frame_de    =shu_zi_post_frame_de    ;
assign      post_rgb         =shu_zi_post_rgb         ;


//wire detect ;
assign detect = !exist_flag_ban &&!exist_flag_xin && !exist_flag_jing&&!exist_flag_fang  ;

wire [7:0] led_value ;
assign led_value = (max_line_right - max_line_left) * 10 / (max_line_down - max_line_up);
assign led_flag = !plate_exist_flag;
wire [15:0] delta;
assign delta = max_line_right - max_line_left;   // 先算差值，位宽自己定
assign wide  = (delta * 67) >> 8;   
assign  tx_flag  = plate_exist_flag    && is_plate ;
assign flag_red   = exist_flag_red     && is_plate ;
assign flag_green = exist_flag_green   && is_plate ;
assign flag_blue  = exist_flag_blue    && is_plate ;
assign flag_yellow=exist_flag_yellow   && is_plate ;
endmodule 

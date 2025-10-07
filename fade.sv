// Fade creates a FSM that creates the fade effect

module fade #(
    parameter INC_DEC_INTERVAL = 12000,     // CLK frequency is 12MHz, so 12,000 cycles is 1ms
    parameter INC_DEC_MAX = 167,            // Transition to next state after 167 increments / decrements, which is 0.167s per transition in FSM and 6 transitions is 1s
    parameter PWM_INTERVAL = 1200,          // CLK frequency is 12MHz, so 1,200 cycles is 100us
    parameter INC_DEC_VAL = PWM_INTERVAL / INC_DEC_MAX
)(
    input logic clk, 
    output logic [$clog2(PWM_INTERVAL) - 1:0] pwm_value_r,
    output logic [$clog2(PWM_INTERVAL) - 1:0] pwm_value_g,
    output logic [$clog2(PWM_INTERVAL) - 1:0] pwm_value_b
);

    // Define state variable values
    localparam Transition1 = 3'b000; //0
    localparam Transition2 = 3'b001; //1
    localparam Transition3 = 3'b010; //2
    localparam Transition4 = 3'b011; //3
    localparam Transition5 = 3'b100; //4
    localparam Transition6 = 3'b101; //5

    // Declare state variables
    logic [2:0] current_state = Transition1;
    logic [2:0] next_state;

    // Declare variables for timing state transitions
    logic [$clog2(INC_DEC_INTERVAL) - 1:0] count = 0;
    logic [$clog2(INC_DEC_MAX) - 1:0] inc_dec_count = 0;
    logic time_to_inc_dec = 1'b0;
    logic time_to_transition = 1'b0;

    initial begin //makes LED start as Red
        pwm_value_r = PWM_INTERVAL;
        pwm_value_g = 0;
        pwm_value_b = 0;
    end

    // Register the next state of the FSM
    always_ff @(posedge clk) begin
        if (time_to_transition)
            current_state <= next_state;
    end

    // Compute the next state of the FSM
    always_comb begin
        case (current_state)
            Transition1:
                next_state = Transition2;
            Transition2:
                next_state = Transition3;
            Transition3:
                next_state = Transition4;
            Transition4:
                next_state = Transition5;
            Transition5:
                next_state = Transition6;
            Transition6:
                next_state = Transition1;
            default: next_state = 3'bxxx; //default case
        endcase
    end

    // Implement counter for incrementing / decrementing PWM value
    always_ff @(posedge clk) begin
        if (count == INC_DEC_INTERVAL - 1) begin
            count <= 0;
            time_to_inc_dec <= 1'b1;
        end
        else begin
            count <= count + 1;
            time_to_inc_dec <= 1'b0;
        end
    end

    // Increment / Decrement PWM value as appropriate given current state
    always_ff @(posedge clk) begin
        if (time_to_inc_dec) begin
        case (current_state)
            Transition1: begin
                pwm_value_r <= PWM_INTERVAL;                //red high
                if (pwm_value_g + INC_DEC_VAL >= PWM_INTERVAL) //stop value from going above PWM_INTERVAL 
                    pwm_value_g <= PWM_INTERVAL;
                else
                    pwm_value_g <= pwm_value_g + INC_DEC_VAL; //green incrementing
                    pwm_value_b <= 0;                           //blue low
            end
            Transition2: begin
                if (pwm_value_r < INC_DEC_VAL)              //stop value from going below 0
                    pwm_value_r <= 0;
                else
                    pwm_value_r <= pwm_value_r - INC_DEC_VAL; //red decrementing
                    pwm_value_g <= PWM_INTERVAL;                //green high
                    pwm_value_b <= 0;                           //blue low
            end
            Transition3: begin
                pwm_value_r <= 0;                            //red low
                pwm_value_g <= PWM_INTERVAL;                 //green high
                if (pwm_value_b + INC_DEC_VAL >= PWM_INTERVAL) //stop value from going above PWM_INTERVAL 
                    pwm_value_b <= PWM_INTERVAL;
                else
                    pwm_value_b <= pwm_value_b + INC_DEC_VAL; //blue incrementing
            end
            Transition4: begin
                pwm_value_r <= 0;                            //red low
                if (pwm_value_g < INC_DEC_VAL)              //stop value from going below 0
                    pwm_value_g <= 0;
                else
                    pwm_value_g <= pwm_value_g - INC_DEC_VAL; //green decrementing
                    pwm_value_b <= PWM_INTERVAL;                 //blue high
            end
            Transition5: begin
                if (pwm_value_r + INC_DEC_VAL >= PWM_INTERVAL) //stop value from going above PWM_INTERVAL 
                    pwm_value_r <= PWM_INTERVAL;
                else
                    pwm_value_r <= pwm_value_r + INC_DEC_VAL;   //red incrementing
                    pwm_value_g <= 0;                           //green low
                    pwm_value_b <= PWM_INTERVAL;                //blue high
            end
            Transition6: begin
                pwm_value_r <= PWM_INTERVAL;                //red high
                pwm_value_g <= 0;                           //green low
                if (pwm_value_b < INC_DEC_VAL)              //stop value from going below 0
                    pwm_value_b <= 0;
                else
                    pwm_value_b <= pwm_value_b - INC_DEC_VAL; //blue decrementing
            end
        endcase
    end
    end

    // Implement counter for timing state transitions
    always_ff @(posedge clk) begin
        if (time_to_inc_dec) begin
            if (inc_dec_count == INC_DEC_MAX - 1) begin
                inc_dec_count <= 0;
                time_to_transition <= 1'b1;
            end
            else begin
                inc_dec_count <= inc_dec_count + 1;
                time_to_transition <= 1'b0;
            end
        end
        else begin
            time_to_transition <= 1'b0;
        end
    end

endmodule
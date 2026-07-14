class c_16_2;
    bit[31:0] local__r_delay = 32'h14;
    rand bit[31:0] r_delay; // rand_mode = ON 

    constraint c_delays_default_this    // (constraint_mode = ON) (InstructionFetchUnit_seq_item.sv:33)
    {
       (r_delay inside {[0:10]});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:29)
    {
       (r_delay == local__r_delay);
    }
endclass

program p_16_2;
    c_16_2 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1zzzz1xx1110z1z0x1xxz111000zxzxxxxzxzxzzxxxxxxxxxzzzxzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

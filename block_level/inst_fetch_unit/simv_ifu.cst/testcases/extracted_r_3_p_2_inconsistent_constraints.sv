class c_3_2;
    bit[31:0] local__r_delay = 32'h14;
    rand bit[31:0] r_delay; // rand_mode = ON 

    constraint c_delays_default_this    // (constraint_mode = ON) (InstructionFetchUnit_seq_item.sv:30)
    {
       (r_delay inside {[0:10]});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:28)
    {
       (r_delay == local__r_delay);
    }
endclass

program p_3_2;
    c_3_2 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz101xxz11010xz1x1x110z1x1x0zx1zxxzzzzzzzzxzxzxxxzzzzzzzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

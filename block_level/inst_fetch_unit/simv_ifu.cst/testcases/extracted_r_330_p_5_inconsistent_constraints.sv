class c_330_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_330_5;
    c_330_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x00xxx1xxxzxxzxz101111zxzx1x01zzxxzxxzxzzxzzzxxzxzxxzzxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

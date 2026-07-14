class c_372_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_372_5;
    c_372_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01x010zxxx0x0x1x011zxz1010zx0xxxzxzzzzzzxzxxxxxxxzxxzzzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

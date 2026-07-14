class c_334_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_334_5;
    c_334_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1x110z01zxz0xzz1x1101010zzzz1xxzxzzzzxxxzxzxzzzzzxzzzxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

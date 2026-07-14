class c_20_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_20_5;
    c_20_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0xx10zx0xzxzzxz0xx1z1xxzx10xxxxxzzzzxzxxxxxzzxzxzzzzzzxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

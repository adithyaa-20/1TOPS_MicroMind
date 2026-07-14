class c_54_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_54_5;
    c_54_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx11xx0xxzz10zx1z1x101zx11z01xxzxzzxzzxzzzxxxxzzzzzxxxzxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

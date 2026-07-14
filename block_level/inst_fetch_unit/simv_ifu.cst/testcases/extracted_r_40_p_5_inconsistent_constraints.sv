class c_40_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_40_5;
    c_40_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1100x100z1xx1100x1zx0zxzz01zxzxzzxzzxzzxxxzxxxxzxxxxzxzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

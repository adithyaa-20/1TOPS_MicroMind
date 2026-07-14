class c_164_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_164_6;
    c_164_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x0zz10100xx1xzz10xz10001xx110xxxzzxzxxxxxzxzzxzzxzzzxzzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

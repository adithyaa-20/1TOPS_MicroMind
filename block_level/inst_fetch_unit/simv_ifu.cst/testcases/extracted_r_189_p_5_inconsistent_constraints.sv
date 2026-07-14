class c_189_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_189_5;
    c_189_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011xz10xx010zzz0x0x1xz0zxz10z0x1zxxxxxxzxxxxzzzxzzxxzxxzxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

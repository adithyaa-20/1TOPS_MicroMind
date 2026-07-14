class c_15_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_15_5;
    c_15_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx10xzxzzx1zz1xzz0z00xz0x111xz0xzzzxzxxxxxzxxzzzxzxxxzzxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_28_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_28_5;
    c_28_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0z11z0x11xzx00z011x1xzx1x00zzzzzzzxxxxxxxzzzxxzxzzxzzzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

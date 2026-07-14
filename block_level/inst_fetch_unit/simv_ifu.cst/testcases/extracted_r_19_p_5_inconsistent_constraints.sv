class c_19_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_19_5;
    c_19_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzx1z11zxx1x0zx01z101x1z1z0x10zxzxxxzzzzxzzxzxxxxxxxxxzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

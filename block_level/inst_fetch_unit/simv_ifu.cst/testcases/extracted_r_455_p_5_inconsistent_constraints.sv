class c_455_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_455_5;
    c_455_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01z1x0xz1z1z11x10010zxz1010xxxxzzxxzzxzzxxxzxxxxzxxxzzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

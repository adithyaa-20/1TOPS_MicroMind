class c_169_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_169_5;
    c_169_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z01z1z1z1zzxx11x10x0x10zzxz1xzzzxzzzzxxzxxzxzzxzxzxzzxxzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

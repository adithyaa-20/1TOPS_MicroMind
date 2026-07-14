class c_6_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_6_6;
    c_6_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz11zz1x01z0zz0zx0zz0xzz1x00zzxzzzxzzzzzxzxzzzzxzxxzzxzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

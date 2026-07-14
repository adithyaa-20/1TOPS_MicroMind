class c_358_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_358_5;
    c_358_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x1z1z01z0zzz000z1x0z001xz1xxz0xzxzxzzxzzxxzzzxxzxxxxzzzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

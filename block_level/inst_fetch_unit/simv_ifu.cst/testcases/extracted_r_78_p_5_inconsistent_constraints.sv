class c_78_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_78_5;
    c_78_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0x01zzx0z1xx01x01z0x11z0110xxxxzxzxxxzxzxxzxxxxxzzxxxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

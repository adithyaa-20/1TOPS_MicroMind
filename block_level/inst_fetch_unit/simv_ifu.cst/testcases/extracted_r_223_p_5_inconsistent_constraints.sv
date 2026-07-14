class c_223_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_223_5;
    c_223_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0111z00x01z0z1zzx0011110001xzzzxzzxzzxxxzxxzxzxzzxxxzzxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

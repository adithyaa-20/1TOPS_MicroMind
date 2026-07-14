class c_62_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_62_6;
    c_62_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011x01z111x0zx1zz0x1zxxzx10zxxxxzzxzzzxzxxxzzxzzzxxxzxxzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

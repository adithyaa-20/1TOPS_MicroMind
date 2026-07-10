class c_1701258_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701258_6;
    c_1701258_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx01z11xz1x10z0xxx0x1zxx01z10xxzxzzxxzxxzzxzxxxzzxzxxxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1700728_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700728_6;
    c_1700728_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011000x00xzz0x100xx0x1zx01z1110zxxzxzxzxzxzxxxzzxzxxzzzzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

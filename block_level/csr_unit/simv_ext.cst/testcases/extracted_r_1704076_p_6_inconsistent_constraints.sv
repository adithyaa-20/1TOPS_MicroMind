class c_1704076_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704076_6;
    c_1704076_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100xx1z1zx01z1z10x10xxz1x00xxzxzxxxxxzzxxxxzxzzzxzxxxxxxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

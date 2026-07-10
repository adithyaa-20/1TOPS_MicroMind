class c_1702207_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702207_6;
    c_1702207_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx01z1xx111zz00z10100zx0zz111zxxzxxxxxxxxzxzzzzzxxzxxxxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

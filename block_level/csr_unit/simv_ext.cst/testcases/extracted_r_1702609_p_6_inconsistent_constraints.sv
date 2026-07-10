class c_1702609_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702609_6;
    c_1702609_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zxx011xx0zz0zx1x01z00xxzzzx1zxzzxzzzxxzxzxzxxzxxzzzxxzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

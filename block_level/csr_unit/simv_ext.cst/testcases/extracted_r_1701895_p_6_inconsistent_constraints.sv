class c_1701895_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701895_6;
    c_1701895_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxx0zx1xzxxx01z01xz001111zz1xx0zzxzxzxxzxxxzzzxxxxxxxzxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

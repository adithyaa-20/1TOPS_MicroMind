class c_1702375_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702375_6;
    c_1702375_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z0z1xx01x00z0z0x0z01z1z11x0x1xxzzzxzzzxzzxzxzzxxxxzzzxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

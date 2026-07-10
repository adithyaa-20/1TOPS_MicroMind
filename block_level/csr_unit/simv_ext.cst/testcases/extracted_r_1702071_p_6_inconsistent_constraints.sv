class c_1702071_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702071_6;
    c_1702071_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z01z01x01z1x101xx1zzxz001xzzx0zxxzzxzxzzxzzxzxzxxxzxxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

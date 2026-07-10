class c_1702832_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702832_6;
    c_1702832_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxz01z0zx1z0z0x1x0zzx001z0xxx01xxxxxxzxxzzzzzxxzzxzzzzzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

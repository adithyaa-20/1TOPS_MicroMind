class c_1702969_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702969_6;
    c_1702969_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z000x01011x0z01z01z0xz0xx1001z0zzzzxzzxzxxxzxzxzxzzzxzxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1703863_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703863_6;
    c_1703863_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01zzz1zx1zzx0xz111z11x01xz01z1xxxxxzzxzzzxxzxzxzzxzxzzxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

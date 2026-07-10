class c_1700817_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700817_6;
    c_1700817_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z000xxz11xz011zz01z10z10zzz1zxxzzzxxzxxxxzzxxxxzzzzzzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

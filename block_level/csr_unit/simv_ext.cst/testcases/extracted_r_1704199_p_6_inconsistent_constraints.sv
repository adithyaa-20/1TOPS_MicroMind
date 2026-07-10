class c_1704199_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704199_6;
    c_1704199_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1zxzzx01z00xz1zxz0x01xx001z100zxzzzxzxxzzxxzxzzxxxzxzzxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

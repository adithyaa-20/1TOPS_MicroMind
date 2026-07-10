class c_1704018_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704018_6;
    c_1704018_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx0z010xxx0zx1xz0xz000x010100zzxzzzzxxzxxzxzzzzxxxxzzxxxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

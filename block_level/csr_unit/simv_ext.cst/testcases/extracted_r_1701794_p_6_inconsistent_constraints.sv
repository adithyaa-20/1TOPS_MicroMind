class c_1701794_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701794_6;
    c_1701794_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00x10x0z10zxz00x0100zxx1x11zxxxxxzzzzxxzxzxxzxxxxxxzxxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1702921_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702921_6;
    c_1702921_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zx1xz01zx01100xx100zxx0zz00x0xzxxxxzzxxxxxzzzxzxxxxxxzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

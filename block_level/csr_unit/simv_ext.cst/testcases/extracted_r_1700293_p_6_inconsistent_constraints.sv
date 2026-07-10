class c_1700293_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700293_6;
    c_1700293_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zxxzx01000z0x10xz0x0z1zx00x1zzzxzxzxzzxzzzzzzxxxxzzxzxzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

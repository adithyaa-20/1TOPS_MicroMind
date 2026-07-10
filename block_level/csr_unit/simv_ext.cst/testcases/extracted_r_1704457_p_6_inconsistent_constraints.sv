class c_1704457_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704457_6;
    c_1704457_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz100zxzxxx11z0z0xz1100z10000zxzxxzzzxxxzxzzzxxxxzzxzxzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

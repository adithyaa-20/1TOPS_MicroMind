class c_1700841_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700841_6;
    c_1700841_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0x0110x101x1xz1z1xx100zxzxz11xxxzxzzzxxxzzzxzxxxxxxxzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

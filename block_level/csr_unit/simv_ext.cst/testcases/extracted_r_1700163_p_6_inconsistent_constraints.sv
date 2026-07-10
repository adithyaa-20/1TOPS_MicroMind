class c_1700163_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700163_6;
    c_1700163_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0x10x010xxz1xxxz1zx1z0zx0011zxzxxzxxxzzzxzxxzxzxxxxzzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

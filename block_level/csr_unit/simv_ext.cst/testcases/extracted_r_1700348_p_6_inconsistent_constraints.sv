class c_1700348_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700348_6;
    c_1700348_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z1001zxxx110z1z0x0x0z111zz0x0xzxxzxzxzzzxzzxxxxxzzzxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

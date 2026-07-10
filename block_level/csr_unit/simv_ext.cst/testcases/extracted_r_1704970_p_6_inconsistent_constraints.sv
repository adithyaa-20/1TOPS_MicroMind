class c_1704970_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704970_6;
    c_1704970_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10110xzx0zxxx110xzz1xzx10x0xzzxzzxzxzzzzxzxxxxzxxzzzzzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

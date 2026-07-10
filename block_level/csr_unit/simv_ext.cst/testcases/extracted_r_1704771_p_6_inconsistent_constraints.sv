class c_1704771_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704771_6;
    c_1704771_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxz1xx000z0z0x00xxxz00xxxxx1zz1xxxzxzzxzzxxxzxxzxzzxzzzzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

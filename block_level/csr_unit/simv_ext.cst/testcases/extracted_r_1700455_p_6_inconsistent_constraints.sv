class c_1700455_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700455_6;
    c_1700455_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1101x1z0x011x0x0xx0zzz1000xxxzxzxzxxzxxxzxxxzxxxzzzzxzxxzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

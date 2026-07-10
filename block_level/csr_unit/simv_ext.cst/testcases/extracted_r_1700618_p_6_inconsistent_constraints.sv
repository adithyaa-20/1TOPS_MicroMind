class c_1700618_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700618_6;
    c_1700618_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000001x1zzzxxz111z1z1zz10z1z0x0zzzxzzzzzxzzxxxxzzxxxxzzzxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

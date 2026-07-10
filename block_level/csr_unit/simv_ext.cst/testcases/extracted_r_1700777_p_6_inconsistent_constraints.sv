class c_1700777_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700777_6;
    c_1700777_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00xxxx0zz10zzz0x0z1x101zxxz1100xzzxxzzxxxxzzxzzzxzxxzxxzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

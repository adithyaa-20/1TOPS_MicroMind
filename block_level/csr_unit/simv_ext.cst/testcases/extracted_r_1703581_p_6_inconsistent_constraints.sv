class c_1703581_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703581_6;
    c_1703581_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0x0zx11x111zz00zz10zz1z00000zzzzxzzzxzxxxxxzzxxxxzzzzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

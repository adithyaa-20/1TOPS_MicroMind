class c_1704711_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704711_6;
    c_1704711_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxz110x0xxx0xxx000xzzx111z01zx1xxzxxxzxxxzxzxxxzxzzzzzxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

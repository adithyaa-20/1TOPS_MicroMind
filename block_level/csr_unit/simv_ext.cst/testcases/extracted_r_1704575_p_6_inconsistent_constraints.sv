class c_1704575_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704575_6;
    c_1704575_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzxzz001zzx0zzzxzz1zxxz1xzzxx0zzxxzzxxxzxxzzxxxzxxxzxxzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1704241_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704241_6;
    c_1704241_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1z00z000xz01zxxzzzx11x01x1zx0zzzzzzxxzxzxzxxzzxzzxzxxxzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1700248_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700248_6;
    c_1700248_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0xx11zzzxzz1z00z0x1x11z1x00xzxxzzzxxzzzxxzxxzxzxzxxxzxzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

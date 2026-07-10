class c_1700119_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700119_6;
    c_1700119_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0z0zzxzz00z0z0xzxzz0011x1z00zxxzxxxzzxxxzxxxxxxxzxxzzxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

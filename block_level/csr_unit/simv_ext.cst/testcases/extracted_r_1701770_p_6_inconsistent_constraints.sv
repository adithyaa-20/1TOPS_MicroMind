class c_1701770_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701770_6;
    c_1701770_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xxz1z0xzz0zzz10z00zzz0xzz0z1xxzzzzxxxzxxzxxzxxzxzzzxxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

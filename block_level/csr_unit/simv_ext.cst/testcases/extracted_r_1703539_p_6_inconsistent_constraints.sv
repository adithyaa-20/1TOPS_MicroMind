class c_1703539_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703539_6;
    c_1703539_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0xxx11zxx00z1z00xzxxz0z0011xxzzzzxzzzzzxzxxxxzzzxzzzxzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

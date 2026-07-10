class c_1702702_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702702_6;
    c_1702702_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110001xxx1xxxzzxz10zzxz0z1xz0z0zxxxzxxzzzzzxzzzxzzxzxzzzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

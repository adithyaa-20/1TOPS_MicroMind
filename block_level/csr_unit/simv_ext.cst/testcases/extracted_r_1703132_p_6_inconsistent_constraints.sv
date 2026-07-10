class c_1703132_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703132_6;
    c_1703132_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000zz0zz1000xxx00z01101111xz1x0xxxxxxzzzzzzzzzxxzxzxzxxxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

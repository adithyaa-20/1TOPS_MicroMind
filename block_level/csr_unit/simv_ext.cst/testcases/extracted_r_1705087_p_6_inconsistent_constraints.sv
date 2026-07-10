class c_1705087_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705087_6;
    c_1705087_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxxz0zz0z0z00z1zz1xx000z0z1x00zzzxxxzzxzzxxzxzxzzxxzxzxzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

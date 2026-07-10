class c_1701601_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701601_6;
    c_1701601_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011xzzx1z0zz10100xxzzzx1z1zxxxzzxzxxzxzzzxzzzxxzzxzxxzzxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1703249_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703249_6;
    c_1703249_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z00zz0010z0zx111zx0x00z101111x1xxzxxxzzxxzzxzzxxxxxxxzxxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

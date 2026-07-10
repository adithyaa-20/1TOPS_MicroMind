class c_1703983_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703983_6;
    c_1703983_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxz1x1x11xxx1x010z1zx0111xxx10xzxzxzzzzxzzzzxzzzxzzxzzxzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

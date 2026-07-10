class c_1701939_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701939_6;
    c_1701939_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zz1xx111zx10xxx10xxx1xz1x1zxx0zzxxzzxzxxzxxzxzxzzxxxzzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

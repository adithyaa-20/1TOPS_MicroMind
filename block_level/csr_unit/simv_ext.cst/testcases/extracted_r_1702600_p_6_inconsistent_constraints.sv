class c_1702600_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702600_6;
    c_1702600_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0z0x1z0x111zxz10x000x0zxz111x1xzzzxzxzzxxxxxxxxzxxxxxxzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

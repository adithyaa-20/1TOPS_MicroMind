class c_1700737_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700737_6;
    c_1700737_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x01xz1z111xz10xx101z100100zxx0zzxxxxxzzxzzxzxxxzxxzxxxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

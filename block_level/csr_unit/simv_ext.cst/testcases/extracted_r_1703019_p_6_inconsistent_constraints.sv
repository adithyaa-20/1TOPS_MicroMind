class c_1703019_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703019_6;
    c_1703019_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10z1zzx0zxxzzzxx1111x00101x001zxzzzzxzzxxzxxxxxzzzxzzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

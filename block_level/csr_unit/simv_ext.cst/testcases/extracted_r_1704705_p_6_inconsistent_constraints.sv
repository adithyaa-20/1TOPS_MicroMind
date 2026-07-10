class c_1704705_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704705_6;
    c_1704705_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zzz1001xxz0x01xx011x10x11z100xxzzzxxzxzxxxzzzxxzxzxzzxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

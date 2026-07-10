class c_1700636_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700636_6;
    c_1700636_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz00100z11z1z0x1101z10z0x10x00xzzxxxxxxxxxzxxxzxxzxzxxzzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

class c_1703628_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703628_6;
    c_1703628_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x1x0xzxxx0x101z00x00xxzx0x000xzxzzxxzzzzxxzzzzzxzzxzzzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

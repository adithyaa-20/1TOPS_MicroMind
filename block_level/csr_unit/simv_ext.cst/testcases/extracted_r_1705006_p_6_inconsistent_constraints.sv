class c_1705006_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705006_6;
    c_1705006_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzzxx1x0x1x11xzx1xzz0010xxx00xxxxxzxxxxzzzxzxxxzzzxxzxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

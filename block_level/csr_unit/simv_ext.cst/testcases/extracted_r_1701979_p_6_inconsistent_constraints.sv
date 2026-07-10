class c_1701979_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701979_6;
    c_1701979_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzx1x1zxx10z011xzx1z1z1xxx10xxxxzxzzxxxzzzzzxxzzzzxxxxxzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

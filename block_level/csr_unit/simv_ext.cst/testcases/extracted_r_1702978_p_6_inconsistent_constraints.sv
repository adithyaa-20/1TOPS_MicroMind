class c_1702978_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702978_6;
    c_1702978_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx1x1xz1x0xz1z0xx1000x01xz0zx1xxxxxzzxzxxzzzxxxzxzxxzxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

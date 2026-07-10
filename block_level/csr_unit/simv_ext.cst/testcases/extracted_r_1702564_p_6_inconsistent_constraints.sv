class c_1702564_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702564_6;
    c_1702564_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xz0zx0x0z1xxx011xz0x101z00xxx1zxzxxxxxxzxxxzzzxzzzzxxxxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

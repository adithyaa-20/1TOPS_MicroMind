class c_1702636_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702636_6;
    c_1702636_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x10z11xxx1z011x0xz10z0zxzz011xzzxzzxzxzxxxzxxxzzxzzxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

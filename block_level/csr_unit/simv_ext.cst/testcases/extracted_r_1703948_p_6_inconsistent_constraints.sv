class c_1703948_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703948_6;
    c_1703948_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxz11x11xz1x000xz00x1011x100zxzxzxxxzxxxzzzzxxxxzzzzxxxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

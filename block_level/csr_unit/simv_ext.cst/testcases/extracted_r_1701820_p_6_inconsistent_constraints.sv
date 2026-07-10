class c_1701820_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701820_6;
    c_1701820_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xx11x0101z011x1z111z1xz0100z1xxzzzxxxxxzxzzxxzxxxxzxzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

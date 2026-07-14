class c_130_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_130_5;
    c_130_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz00zz10xxx1zx110000xzz01xzzz0zxxxxzzzxxxxxxxzxzzxzxzxxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

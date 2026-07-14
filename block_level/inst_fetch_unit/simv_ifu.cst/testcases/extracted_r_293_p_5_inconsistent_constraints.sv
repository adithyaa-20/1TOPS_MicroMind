class c_293_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_293_5;
    c_293_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx10z01xx010zzzz00x0x11zxx1zz01xxzzzxzzzzzzxxxxzxxzzzzzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram

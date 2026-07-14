class c_271_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_271_5;
    c_271_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0xz01xx011x0z0x001xx0z101z01xzzzzxxzzzxxxzzxxxzxxxxzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
